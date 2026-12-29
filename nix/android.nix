{
  config,
  lib,
  nixpkgs,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (pkgs) git;
  inherit (config.sickle) flutterRoot;

  androidPkgs = import nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };

  # patchelf 0.19.2 breaks the ninja that comes with Android's cmake (NixOS/nixpkgs#577387), so an
  # older one adapts Android's packages.
  compose = androidPkgs.androidenv.composeAndroidPackages.override {
    callPackage = androidPkgs.newScope {
      autoPatchelfHook = androidPkgs.makeSetupHook {
        name = "auto-patchelf-hook-with-older-patchelf";
        propagatedBuildInputs = [
          (androidPkgs.patchelf.overrideAttrs (
            after: _: {
              version = "0.15.2";
              src = androidPkgs.fetchurl {
                url = "https://github.com/NixOS/patchelf/releases/download/${after.version}/patchelf-${after.version}.tar.bz2";
                hash = "sha256-F3RfVkFZyOIo/EEtplogSLhGxLa0Igt3y/IkFuAvLXw=";
              };
            }
          ))
          androidPkgs.autoPatchelfHook
        ];
      } (androidPkgs.writeText "nothing.sh" "");
    };
  };

  composed =
    more:
    let
      android = compose (
        {
          platformVersions = [
            "36"
            "37"
          ];
          buildToolsVersions = [
            "35.0.0"
            "36.0.0"
          ];
          includeNDK = true;
          ndkVersions = [ "28.2.13676358" ];
          cmakeVersions = [ "3.22.1" ];
        }
        // more
      );
    in
    "${android.androidsdk}/libexec/android-sdk";

  sdk = composed { };

  # The emulator and its image are as large as all else together, and no build needs them.
  emulatorSdk = composed {
    includeEmulator = true;
    includeSystemImages = true;
    systemImageTypes = [ "google_apis" ];
    abiVersions = [ "arm64-v8a" ];
  };
  ublock = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5290541/ublock_origin-1.77.0.xpi";
    hash = "sha256-iU6kje3SamN6uYumJ65wt+2UeY6r/UsIn15ec1JKJOs=";
  };
  jdk = pkgs.jdk17;
  gradle = pkgs.gradle_9;
  adb = "${sdk}/platform-tools/adb";
  state = ''"''${XDG_CACHE_HOME:-$HOME/.cache}/sickle/android"'';
  apk = "android/app/build/outputs/apk/debug/app-debug.apk";
  package = "app.sickle";
  keystore = ''"''${XDG_CONFIG_HOME:-$HOME/.config}/sickle/android-release.p12"'';
  keychainItem = "Sickle Android release key";

  # Hands a release build the key and its password, or stops with how to make the key.
  releaseKey = ''
    set -euo pipefail
    if [ ! -f ${keystore} ]; then
      printf '%s\n' 'no Android release key: make one with nix run .#android-key, once.' >&2
      exit 1
    fi
    export SICKLE_RELEASE_KEYSTORE=${keystore}
    SICKLE_RELEASE_PASSWORD="$(/usr/bin/security find-generic-password -s '${keychainItem}' -w)"
    export SICKLE_RELEASE_PASSWORD
  '';

  environmentWith = sdk: ''
    export ANDROID_HOME="${sdk}"
    export ANDROID_SDK_ROOT="${sdk}"
    export JAVA_HOME="${jdk.home}"
    export ANDROID_AVD_HOME=${state}/avd
    export GRADLE_USER_HOME=${state}/gradle
  '';
  environment = environmentWith sdk;

  assemble =
    variant: output:
    atRoot ''
      ${lib.getExe config.flake.apps.proto-dart}
      ${flutterRoot}
      (cd shell && "$FLUTTER_ROOT/bin/flutter" pub get >&2)
      printf 'flutter.sdk=%s\nsdk.dir=%s\n' "$FLUTTER_ROOT" "$ANDROID_HOME" > android/local.properties
      mkdir -p android/app/src/main/assets
      rm -rf android/app/src/main/assets/ublock-origin android/app/src/main/assets/ublock-origin.xpi
      ${pkgs.unzip}/bin/unzip -q ${ublock} -d android/app/src/main/assets/ublock-origin
      chmod -R u+w android/app/src/main/assets/ublock-origin
      (cd android && ${gradle}/bin/gradle --quiet -Ptarget-platform=android-arm64 assemble${variant} >&2)
      printf '%s\n' "$PWD/${output}"
    '';
  atRoot = lines: ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    ${environment}
    ${lines}
  '';
in
{
  options.sickle.androidSdk = mkOption {
    type = types.str;
    description = "The Android SDK, with the platform, build tools and NDK that Sickle's Android app builds with";
  };

  config = {
    sickle.androidSdk = sdk;

    tasks = {
      android-build = {
        description = "Build the Android app's debug APK and print its path";
        body = assemble "Debug" apk;
      };

      android-release = {
        description = "Build the Android app's release APK, with Flutter compiled ahead of time, and print its path";
        body = releaseKey + assemble "Release" "android/app/build/outputs/apk/release/app-release.apk";
      };

      android-key = {
        description = "Make the key release APKs are signed with, once: a phone only takes an update signed with the key it was installed with, so keep a copy of the file it names";
        body = ''
          set -euo pipefail
          if [ -f ${keystore} ]; then
            printf '%s\n' "the Android release key is already at "${keystore} >&2
            exit 1
          fi
          mkdir -p "$(dirname ${keystore})"
          password="$(${pkgs.openssl}/bin/openssl rand -base64 33)"
          /usr/bin/security add-generic-password -U -a sickle -s '${keychainItem}' -w "$password"
          ${jdk}/bin/keytool -genkeypair -storetype PKCS12 -keystore ${keystore} \
            -storepass "$password" -alias sickle -keyalg RSA -keysize 4096 -validity 10000 \
            -dname 'CN=Sickle' >&2
          chmod 600 ${keystore}
          printf '%s\n' ${keystore}
        '';
      };

      android-emulator = {
        description = "Start the Android emulator Sickle is driven in, creating its device the first time";
        body = ''
          set -euo pipefail
          ${environmentWith emulatorSdk}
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
          if ${adb} devices | grep -q '^emulator-'; then
            printf '%s\n' 'the emulator is already running' >&2
            exit 0
          fi
          nohup "${emulatorSdk}/emulator/emulator" -avd sickle -no-window -no-audio -no-boot-anim \
            -gpu swiftshader_indirect > ${state}/emulator.log 2>&1 &
          ${adb} wait-for-device
          until [ "$(${adb} shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
            sleep 2
          done
          printf '%s\n' 'the emulator is up' >&2
        '';
      };

      android-run = {
        description = "Build the Android app, install it on the device ANDROID_SERIAL names, or the only one connected, and open it";
        body = atRoot ''
          built="$(${lib.getExe config.flake.apps.android-build})"
          ${adb} install -r "$built" >&2
          ${adb} shell am start -n ${package}/.MainActivity >&2
        '';
      };

      android-shot = {
        description = "Save a screenshot of the connected device or emulator to the file given";
        body = ''
          set -euo pipefail
          ${environment}
          ${adb} exec-out screencap -p > "$1"
          printf '%s\n' "$1"
        '';
      };

      adb = {
        description = "Run the Android SDK's adb, for pairing and connecting a phone over wireless debugging";
        body = ''
          set -euo pipefail
          ${environment}
          exec ${adb} "$@"
        '';
      };
    };
  };
}
