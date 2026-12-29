{
  config,
  lib,
  pkgs,
  protoc-gen-dart-adt,
  ...
}:
let
  inherit (pkgs) git;
  inherit (config.sickle) flutterRoot;

  protoSource = lib.fileset.toSource {
    root = ../proto;
    fileset = ../proto;
  };

  proto-dart =
    pkgs.runCommand "sickle-sync-proto-dart"
      {
        nativeBuildInputs = [
          pkgs.protobuf
          protoc-gen-dart-adt.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      }
      ''
        mkdir -p "$out"
        protoc --dart_out=grpc:"$out" -I ${protoSource} sickle/sync/v1/sync.proto
      '';

  placeProto = ''
    rm -rf core/lib/src/sync/proto
    mkdir -p core/lib/src/sync/proto
    cp -r ${proto-dart}/. core/lib/src/sync/proto/
    chmod -R u+w core/lib/src/sync/proto
  '';

  # The core and the shell side by side, as the shell's lock expects them, with the generated protocol,
  # which is never committed.
  dartSource = pkgs.runCommandLocal "source" { } ''
    cp -r ${
      lib.fileset.toSource {
        root = ../.;
        fileset = lib.fileset.unions [
          ../core
          ../shell
        ];
      }
    } "$out"
    chmod -R u+w "$out"
    mkdir -p "$out/core/lib/src/sync"
    cp -r ${proto-dart} "$out/core/lib/src/sync/proto"
  '';

  # Nothing is built for a platform, so the web's variant of the builder does: it has the SDK and the
  # packages of the lock, and needs no desktop's libraries.
  checked =
    package: test:
    pkgs.flutter.buildFlutterApplication {
      pname = "sickle-${package}-check";
      version = "0.1.0";
      src = dartSource;
      sourceRoot = "source/${package}";
      targetFlutterPlatform = "web";
      __darwinAllowLocalNetworking = true;
      pubspecLock = lib.importJSON ../${package}/pubspec.lock.json;
      nativeBuildInputs = [ pkgs.jq ];
      # The builder does not say which version of the language our packages are written in, and the
      # tools then take the newest, whose layout is another.
      preBuild = ''
        version="$(sed -n 's/^  sdk: ^\([0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)"
        jq --arg version "$version" \
          '(.packages[] | select(.name == "sickle_core" or .name == "shell")).languageVersion = $version' \
          .dart_tool/package_config.json > "$TMPDIR/package_config.json"
        rm -f .dart_tool/package_config.json
        cp "$TMPDIR/package_config.json" .dart_tool/package_config.json
      '';
      buildPhase = ''
        runHook preBuild
        dart format --output=none --set-exit-if-changed lib test
        dart analyze --fatal-infos
        ${test}
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        touch "$out"
        runHook postInstall
      '';
    };

  inShell = lines: ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    ${placeProto}
    ${flutterRoot}
    cd shell
    ${lines}
  '';
in
{
  flake.packages = { inherit proto-dart; };

  flake.output.checks = {
    # Against a relay too, over which two devices link and share their tabs. `packageRun` is the
    # builder's `dart run`, which asks nobody for the packages.
    core = checked "core" ''
      ${lib.getExe config.flake.packages.sickle-sync-server} --database "$TMPDIR/sync.sqlite" &
      SICKLE_SYNC_SERVER=http://127.0.0.1:8650 packageRun test
    '';
    shell = checked "shell" "flutter test --no-pub";

    # Nix reads the locks as JSON, since it cannot read YAML.
    dart-locks = pkgs.runCommandLocal "dart-locks" { nativeBuildInputs = [ pkgs.yq ]; } ''
      for package in ${../core} ${../shell}; do
        yq . "$package/pubspec.lock" | diff "$package/pubspec.lock.json" - || {
          echo "a lock changed: nix run .#dart-locks"
          exit 1
        }
      done
      touch "$out"
    '';
  };

  tasks = {
    proto-dart = {
      description = "Place the Dart code generated from the sync protocol where the core imports it";
      body = ''
        set -euo pipefail
        cd "$(${git}/bin/git rev-parse --show-toplevel)"
        ${placeProto}
      '';
    };

    dart-locks = {
      description = "Write the core's and the shell's locks as JSON, which the checks read";
      body = ''
        set -euo pipefail
        cd "$(${git}/bin/git rev-parse --show-toplevel)"
        for package in core shell; do
          ${pkgs.yq}/bin/yq . "$package/pubspec.lock" > "$package/pubspec.lock.json"
        done
      '';
    };

    frameworks = {
      description = "Build the shell into xcframeworks the macOS app links";
      body = inShell ''
        "$FLUTTER_ROOT/bin/flutter" pub get
        "$FLUTTER_ROOT/bin/flutter" build macos-framework --no-profile --no-codesign --output=../macos/Flutter
        for xcframework in ../macos/Flutter/Release/*.xcframework; do
          rm -rf "$xcframework/_CodeSignature"
          for framework in "$xcframework"/*/*.framework; do
            /usr/bin/codesign --force --sign - "$framework"
          done
        done
      '';
    };

    dart-check = {
      description = "Analyse, test and format-check the shell's and the core's Dart in the working tree, as the checks core and shell do";
      body = inShell ''
        "$FLUTTER_ROOT/bin/flutter" pub get
        "$FLUTTER_ROOT/bin/dart" analyze --fatal-infos
        "$FLUTTER_ROOT/bin/flutter" test
        "$FLUTTER_ROOT/bin/dart" format --output=none --set-exit-if-changed lib test
        cd ../core
        "$FLUTTER_ROOT/bin/dart" pub get
        "$FLUTTER_ROOT/bin/dart" analyze --fatal-infos
        "$FLUTTER_ROOT/bin/dart" test
        "$FLUTTER_ROOT/bin/dart" format --output=none --set-exit-if-changed lib test
      '';
    };

    pigeon = {
      description = "Regenerate the Swift, Kotlin and Dart sides of the shell bridges from pigeons/sidebar.dart and pigeons/mobile.dart";
      body = inShell ''
        "$FLUTTER_ROOT/bin/flutter" pub get
        "$FLUTTER_ROOT/bin/dart" run pigeon --input pigeons/sidebar.dart
        "$FLUTTER_ROOT/bin/dart" run pigeon --input pigeons/mobile.dart
        "$FLUTTER_ROOT/bin/dart" format lib/bridge lib/mobile/bridge
        /usr/bin/sed -i "" -f ${../nix/pigeon-isolation.sed} ../macos/Sickle/Bridge/Sidebar.g.swift
      '';
    };

    dart-codegen = {
      description = "Run the shell's and the core's generators, whose output is committed";
      body = inShell ''
        "$FLUTTER_ROOT/bin/flutter" pub get
        "$FLUTTER_ROOT/bin/dart" run build_runner build --delete-conflicting-outputs
        cd ../core
        "$FLUTTER_ROOT/bin/dart" pub get
        "$FLUTTER_ROOT/bin/dart" run build_runner build
      '';
    };
  };
}
