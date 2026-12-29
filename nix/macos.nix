# The Mac app. Xcode builds it from a project that XcodeGen writes, with the shell as frameworks.
{
  task,
  check,
  job,
  parts,
  lib,
  pkgs,
  system,
  inputs,
  ...
}:
let
  xcodebuild = "/usr/bin/xcodebuild";

  # Outside the folders that macOS guards with a prompt, since the test host opens frameworks there.
  derived = "\${XDG_CACHE_HOME:-$HOME/.cache}/sickle/DerivedData";
  app = "${derived}/Build/Products/Release/Sickle.app";

  # Without the certificate, on another's Mac or in CI, the app is signed for this Mac alone. The hardened
  # runtime would then refuse the frameworks, which no team has signed.
  xcode = configuration: arguments: ''
    if ! ${xcodebuild} -version >/dev/null 2>&1; then
      printf '%s\n' 'Xcode does not answer at ${xcodebuild}: install it and point xcode-select at it.' >&2
      exit 1
    fi
    frameworks
    xcodeproj
    signing=()
    team="$(/usr/bin/sed -n 's/^ *DEVELOPMENT_TEAM: //p' macos/project.yml)"
    if ! /usr/bin/security find-identity -v -p codesigning | grep -q "Developer ID Application: .*($team)"; then
      signing=(CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= ENABLE_HARDENED_RUNTIME=NO OTHER_CODE_SIGN_FLAGS=)
    fi
    cd macos
    ${xcodebuild} -project Sickle.xcodeproj -scheme Sickle -configuration ${configuration} \
      -destination 'platform=macOS,arch=arm64' -derivedDataPath "${derived}" -quiet \
      ${arguments}
  '';
  xcodeTools = [
    parts.frameworks
    parts.xcodeproj
  ];

  # The app that `build` left, and where its archive goes.
  packed = ''
    if [ ! -d "${app}" ]; then
      printf '%s\n' 'needs a built app: run nix run .#build first.' >&2
      exit 1
    fi
    version="$(/usr/bin/defaults read "${app}/Contents/Info.plist" CFBundleShortVersionString)"
    sha="$(git rev-parse --short HEAD)"
    mkdir -p dist
    zip="dist/Sickle-$version-$sha.zip"
    archive() {
      rm -f "$zip"
      /usr/bin/ditto -c -k --keepParent "${app}" "$zip"
      printf '%s\n' "$zip"
    }
  '';
in
{
  xcodeproj = task {
    about = "Generate macos/Sickle.xcodeproj from project.yml";
    on = "darwin";
    tools = [ pkgs.xcodegen ];
    run = ''
      cd macos
      xcodegen generate --quiet
    '';
  };

  build = task {
    about = "Build Sickle.app: the shell frameworks, the project, then Xcode";
    on = "darwin";
    tools = xcodeTools;
    run = ''
      ${xcode "Release" ''CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO OTHER_CODE_SIGN_FLAGS=--timestamp "''${signing[@]}" build''}
      printf '%s\n' "${app}"
    '';
  };

  build-debug = task {
    about = "Build the Debug Sickle.app, the one that answers the SICKLE_SNAPSHOT development hooks";
    on = "darwin";
    tools = xcodeTools;
    run = ''
      ${xcode "Debug" ''"''${signing[@]}" build''}
      printf '%s\n' "${derived}/Build/Products/Debug/Sickle.app"
    '';
  };

  run = task {
    about = "Build Sickle.app and open it";
    on = "darwin";
    tools = [ parts.build ];
    run = ''
      build
      /usr/bin/open "${app}"
    '';
  };

  install = task {
    about = "Build the Release Sickle.app and copy it over /Applications/Sickle.app; a running Sickle notices and offers to restart into it";
    on = "darwin";
    tools = [
      parts.build
      pkgs.rsync
    ];
    run = ''
      build
      rsync -a --delete "${app}/" /Applications/Sickle.app/
      printf '%s\n' 'Installed /Applications/Sickle.app'
    '';
  };

  swift-test = task {
    about = "Run the Swift unit tests through Xcode";
    on = "darwin";
    tools = xcodeTools ++ [ pkgs.jq ];
    run = ''
      ${xcode "Debug" ''"''${signing[@]}" test''}
      newest="$(/bin/ls -td "${derived}"/Logs/Test/*.xcresult | head -1)"
      /usr/bin/xcrun xcresulttool get test-results summary --path "$newest" \
        | jq -r '"swift tests: \(.passedTests) passed, \(.failedTests) failed"'
    '';
  };

  # The Mac app is built with this Xcode, which a runner for macOS 26 doesn't have.
  mac = job {
    system = "aarch64-darwin";
    machine = "xcode-27";
    checks = [ "swift-lint" ];
    runs = [ "swift-test" ];
  };

  package = task {
    about = "Zip the built Release Sickle.app into dist/ after checking its Developer ID signature";
    on = "darwin";
    tools = [ pkgs.git ];
    run = ''
      ${packed}
      /usr/bin/codesign --verify --deep --strict "${app}"
      if /usr/bin/codesign -d --entitlements :- "${app}" 2>/dev/null | grep -q get-task-allow; then
        printf '%s\n' 'the app still carries get-task-allow: rebuild with nix run .#build.' >&2
        exit 1
      fi
      archive
    '';
  };

  notarize = task {
    about = "Send the packaged app to Apple's notary service with the sickle keychain profile, staple the ticket and zip again";
    on = "darwin";
    tools = [ pkgs.git ];
    run = ''
      ${packed}
      archive
      /usr/bin/xcrun notarytool submit "$zip" --keychain-profile sickle --wait
      /usr/bin/xcrun stapler staple "${app}"
      archive
      /usr/sbin/spctl -a -vv "${app}"
    '';
  };

  measure = task {
    about = "Measure the built Sickle.app against Safari on this Mac and record it under measurements/";
    on = "darwin";
    tools = [ pkgs.python3 ];
    run = ''
      if [ ! -d "${app}" ]; then
        printf '%s\n' 'measure needs a built app: run nix run .#build first.' >&2
        exit 1
      fi
      python3 -I measure/measure.py --app "${app}" --out measurements "$@"
    '';
  };

  trace = task {
    about = "Print the timings Sickle recorded for its last Command Bar and Little window openings";
    on = "darwin";
    run = ''
      file="$HOME/Library/Containers/app.sickle/Data/Library/Application Support/Sickle/trace.log"
      if [ ! -f "$file" ]; then
        printf '%s\n' 'No trace yet: open the Command Bar or a Little window first.' >&2
        exit 1
      fi
      tail -n "''${1:-120}" "$file"
    '';
  };

  icon = task {
    about = "Draw the app icon from macos/icon/icon.swift into macos/Sickle/Resources/Sickle.icns and Android's adaptive icon foreground";
    on = "darwin";
    run = ''
      work="$(mktemp -d)"
      /usr/bin/xcrun swiftc -O -o "$work/icon" macos/icon/icon.swift
      "$work/icon" "$work/Sickle.iconset"
      mkdir -p macos/Sickle/Resources
      /usr/bin/iconutil -c icns "$work/Sickle.iconset" -o macos/Sickle/Resources/Sickle.icns
      cp "$work/Sickle.iconset/icon_256x256.png" macos/icon/preview.png
      "$work/icon" android/app/src/main/res android
    '';
  };
}
# Nixpkgs has SwiftLint for the Mac alone.
// lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
  swift-lint = check {
    tools = [ inputs.nixpkgs-swift.legacyPackages.${system}.swiftlint ];
    run = ''
      cd ${
        lib.fileset.toSource {
          root = ../.;
          fileset = lib.fileset.unions [
            ../macos/Sickle
            ../.swiftlint.yml
          ];
        }
      }
      swiftlint lint --strict --quiet --no-cache macos/Sickle
    '';
  };
}
