# The core and the shell, in Dart.
{
  flutter,
  task,
  parts,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  updates = import ./updates.nix { inherit pkgs inputs; };

  # `flutter` and `dart`, and what is laid into the shell and the core before they are built.
  tools = [
    flutter.sdk
    parts.shell.lay
  ];
in
{
  # Tested against a relay too, over which two devices link and share their tabs.
  core = flutter {
    src = ../core;
    messages = parts.contract;
    beforeTests = ''
      ${lib.getExe parts.sickle-sync-server} --database "$TMPDIR/sync.sqlite" &
      export SICKLE_SYNC_SERVER=http://127.0.0.1:8650
    '';
  };

  # The interface. Android's app is one of its own around it.
  shell = flutter {
    src = ../shell;
    packages = [ parts.core ];
    targets = [ "android" ];
    gradleProject = ../android;
    defines = {
      SICKLE_UPDATES = updates.listen;
      SICKLE_RELEASES = updates.files;
    };
    files."packages/molt" = updates.molt;
    files."android/updates.properties" = pkgs.writeText "updates.properties" ''
      key=${updates.key}
      listen=${lib.removeSuffix "/${updates.app}" updates.listen}
      signer=${updates.signer}
      app=${updates.app}
      build=${updates.build}
    '';
    files."android/app/src/main/assets/ublock-origin" = pkgs.fetchzip {
      url = "https://addons.mozilla.org/firefox/downloads/file/5290541/ublock_origin-1.77.0.xpi";
      extension = "zip";
      stripRoot = false;
      hash = "sha256-eMA8ObyUACpTSCx7UxVM+W7ThLiXI6F0nrtvSl9mabQ=";
    };
  };

  frameworks = task {
    about = "Build the shell into xcframeworks the macOS app links; with SICKLE_UPDATES and SICKLE_RELEASES, an app that hears of updates from the one and takes them from the other";
    on = "darwin";
    # Without what Flutter has for the other platforms, and the debug build that nothing links.
    tools = [
      (flutter.sdkFor [ "macos" ])
      parts.shell.lay
    ];
    run = ''
      lay-shell
      cd shell
      flutter pub get
      flutter build macos-framework --no-debug --no-profile --no-codesign --no-plugins --output=../macos/Flutter \
        --dart-define=SICKLE_UPDATES="''${SICKLE_UPDATES:-}" \
        --dart-define=SICKLE_RELEASES="''${SICKLE_RELEASES:-}" \
        --dart-define=SICKLE_UPDATE_EAGERLY="''${SICKLE_UPDATE_EAGERLY:-}"
      for xcframework in ../macos/Flutter/Release/*.xcframework; do
        rm -rf "$xcframework/_CodeSignature"
        for framework in "$xcframework"/*/*.framework; do
          /usr/bin/codesign --force --sign - "$framework"
        done
      done
    '';
  };

  dart-check = task {
    about = "Analyse, test and format-check the shell's and the core's Dart in the working tree, as the checks core and shell do";
    inherit tools;
    run = ''
      lay-shell
      cd shell
      flutter pub get
      dart analyze --fatal-infos
      flutter test
      dart format --output=none --set-exit-if-changed lib test
      cd ../core
      dart pub get
      dart analyze --fatal-infos
      dart test
      dart format --output=none --set-exit-if-changed lib test
    '';
  };

  pigeon = task {
    about = "Regenerate the Swift, Kotlin and Dart sides of the shell bridges from pigeons/sidebar.dart and pigeons/mobile.dart";
    on = "darwin";
    inherit tools;
    run = ''
      lay-shell
      cd shell
      flutter pub get
      dart run pigeon --input pigeons/sidebar.dart
      dart run pigeon --input pigeons/mobile.dart
      dart format lib/bridge lib/mobile/bridge
      /usr/bin/sed -i "" -f ${../nix/pigeon-isolation.sed} ../macos/Sickle/Bridge/Sidebar.g.swift
    '';
  };
}
