# What is done with the Android app on the machine of the one who writes it. The app itself is the
# package `shell-apk` (dart.nix), which Nix builds on x86_64 Linux: a Mac needs such a machine as a builder.
{
  check,
  task,
  parts,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  nixpkgs = import inputs.core-flake.inputs.nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };

  # The emulator and its image are as large as all else together, and no build needs them.
  emulatorSdk = "${
    (nixpkgs.androidenv.composeAndroidPackages {
      platformVersions = [ "36" ];
      includeEmulator = true;
      includeSystemImages = true;
      systemImageTypes = [ "google_apis" ];
      abiVersions = [ "arm64-v8a" ];
    }).androidsdk
  }/libexec/android-sdk";

  # A port of its own, since others may have emulators here too.
  port = "5560";

  state = ''"''${XDG_CACHE_HOME:-$HOME/.cache}/sickle/android"'';
  keystore = ''"''${XDG_CONFIG_HOME:-$HOME/.config}/sickle/android-release.p12"'';
  keychainItem = "Sickle Android release key";

  # Numbered with the time of the commit, so that Android takes it for newer than the ones before.
  built = "$(nix build --no-link --print-out-paths .#packages.x86_64-linux.shell-apk.numbered)/shell.apk";
in
{
  android-build = task {
    about = "Build the Android app, sign it with this machine's debug key and print its path";
    tools = [
      pkgs.apksigner
      pkgs.jdk17
    ];
    run = ''
      built="${built}"
      # The one that Android's own tools make, so that an app they installed can be updated.
      key="$HOME/.android/debug.keystore"
      if [ ! -f "$key" ]; then
        mkdir -p "$(dirname "$key")"
        keytool -genkeypair -keystore "$key" -storepass android -alias androiddebugkey \
          -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Android Debug,O=Android,C=US' >&2
      fi
      mkdir -p dist
      apksigner sign --ks "$key" --ks-pass pass:android --out dist/sickle-debug.apk "$built"
      printf '%s\n' "$PWD/dist/sickle-debug.apk"
    '';
  };

  # The check `shell-apk-signs` does what this one does, but for the program itself.
  android-build-is-there = check { run = "test -x ${lib.getExe parts.android-build}"; };

  android-release = task {
    about = "Build dist/sickle-android.apk for anyone, and for the updates: the Android app, signed with the release key";
    on = "darwin";
    tools = [
      pkgs.apksigner
      pkgs.git
    ];
    run = ''
      if [ -n "$(git status --porcelain)" ]; then
        printf '%s\n' 'android-release: a release is of a commit, and the tree has changes that are in none.' >&2
        exit 1
      fi
      if [ ! -f ${keystore} ]; then
        printf '%s\n' 'no Android release key: make one with nix run .#android-key, once.' >&2
        exit 1
      fi
      password="$(/usr/bin/security find-generic-password -s '${keychainItem}' -w)"
      export password
      built="${built}"
      mkdir -p dist
      apksigner sign --ks ${keystore} --ks-pass env:password --v4-signing-enabled false --out dist/sickle-android.apk "$built"
      printf '%s\n' "$PWD/dist/sickle-android.apk"
    '';
  };

  android-key = task {
    about = "Make the key release APKs are signed with, once: a phone only takes an update signed with the key it was installed with, so keep a copy of the file it names";
    on = "darwin";
    tools = [
      pkgs.jdk17
      pkgs.openssl
    ];
    run = ''
      if [ -f ${keystore} ]; then
        printf '%s\n' "the Android release key is already at "${keystore} >&2
        exit 1
      fi
      mkdir -p "$(dirname ${keystore})"
      password="$(openssl rand -base64 33)"
      /usr/bin/security add-generic-password -U -a sickle -s '${keychainItem}' -w "$password"
      keytool -genkeypair -storetype PKCS12 -keystore ${keystore} \
        -storepass "$password" -alias sickle -keyalg RSA -keysize 4096 -validity 10000 \
        -dname 'CN=Sickle' >&2
      chmod 600 ${keystore}
      printf '%s\n' ${keystore}
    '';
  };

  android-emulator = task {
    about = "Start the Android emulator Sickle is driven in, creating its device the first time";
    tools = [
      pkgs.android-tools
      pkgs.jdk17
    ];
    run = ''
      export ANDROID_HOME="${emulatorSdk}" ANDROID_SDK_ROOT="${emulatorSdk}"
      export JAVA_HOME="${pkgs.jdk17.home}"
      export ANDROID_AVD_HOME=${state}/avd
      mkdir -p "$ANDROID_AVD_HOME"
      if [ ! -d "$ANDROID_AVD_HOME/sickle.avd" ]; then
        avdmanager="$(echo ${emulatorSdk}/cmdline-tools/*/bin/avdmanager)"
        image='system-images;android-36;google_apis;arm64-v8a'
        if "$avdmanager" list device -c 2>/dev/null | grep -qx pixel_9a; then
          printf 'no\n' | "$avdmanager" create avd --force --name sickle --package "$image" --device pixel_9a >&2
        else
          printf 'no\n' | "$avdmanager" create avd --force --name sickle --package "$image" >&2
        fi
      fi
      if adb devices | grep -q '^emulator-${port}'; then
        printf '%s\n' 'the emulator is already running' >&2
        exit 0
      fi
      nohup "${emulatorSdk}/emulator/emulator" -avd sickle -port ${port} -no-window -no-audio -no-boot-anim \
        -gpu swiftshader_indirect > ${state}/emulator.log 2>&1 &
      adb -s emulator-${port} wait-for-device
      until [ "$(adb -s emulator-${port} shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
        sleep 2
      done
      printf '%s\n' 'the emulator is up' >&2
    '';
  };

  android-update-test = task {
    about = "In the emulator given, as adb devices names it, let a copy of Sickle with keys of its own update itself with nobody touching it";
    tools = [
      inputs.molt.packages.${pkgs.stdenv.hostPlatform.system}.molt
      inputs.molt.packages.${pkgs.stdenv.hostPlatform.system}.molt-push
      pkgs.android-tools
      pkgs.apksigner
      pkgs.darkhttpd
      pkgs.jdk17
    ];
    run = "exec bash ${./android-update-test.sh} \"$@\"";
  };

  android-run = task {
    about = "Build the Android app, install it on the device ANDROID_SERIAL names, or the only one connected, and open it";
    tools = [
      parts.android-build
      pkgs.android-tools
    ];
    run = ''
      signed="$(android-build)"
      adb install -r "$signed" >&2
      adb shell am start -n app.sickle/.MainActivity >&2
    '';
  };

  android-shot = task {
    about = "Save a screenshot of the connected device or emulator to the file given";
    tools = [ pkgs.android-tools ];
    run = ''
      cd "$OLDPWD"
      adb exec-out screencap -p > "$1"
      printf '%s\n' "$1"
    '';
  };

  adb = task {
    about = "Run Android's adb, for pairing and connecting a phone over wireless debugging";
    run = ''
      cd "$OLDPWD"
      exec ${lib.getExe' pkgs.android-tools "adb"} "$@"
    '';
  };
}
