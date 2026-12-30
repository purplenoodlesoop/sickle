# The Mac app. Xcode builds it from a project that XcodeGen writes, with the shell as frameworks.
{
  task,
  flutter,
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
  updates = import ./updates.nix { inherit pkgs inputs; };
  molt = inputs.molt.packages.${system}.molt;

  xcodebuild = "/usr/bin/xcodebuild";

  # Outside the folders that macOS guards with a prompt, since the test host opens frameworks there.
  derived = "\${SICKLE_DERIVED:-\${XDG_CACHE_HOME:-$HOME/.cache}/sickle/DerivedData}";
  app = "${derived}/Build/Products/Release/Sickle.app";

  # Without the certificate, on another's Mac or in CI, the app is signed for this Mac alone. The hardened
  # runtime would then refuse the frameworks, which no team has signed. Such an app stays what its owner
  # built, and so does a Debug one: neither listens for updates.
  #
  # The test of the updates gives a build another place, identifier, number and key.
  xcode = configuration: arguments: ''
    if ! ${xcodebuild} -version >/dev/null 2>&1; then
      printf '%s\n' 'Xcode does not answer at ${xcodebuild}: install it and point xcode-select at it.' >&2
      exit 1
    fi
    signing=()
    team="$(/usr/bin/sed -n 's/^ *DEVELOPMENT_TEAM: //p' macos/project.yml)"
    if ! /usr/bin/security find-identity -v -p codesigning | grep -q "Developer ID Application: .*($team)"; then
      signing=(CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= ENABLE_HARDENED_RUNTIME=NO OTHER_CODE_SIGN_FLAGS=)
      SICKLE_UPDATES=
    fi
    export SICKLE_UPDATES
    frameworks
    xcodeproj
    settings=(
      "CURRENT_PROJECT_VERSION=''${SICKLE_BUILD:-$(git log -1 --format=%ct)}"
      "SICKLE_DART=$(command -v dart)"
    )
    [ -z "''${SICKLE_UPDATE_KEY:-}" ] || settings+=("MOLT_KEY=$SICKLE_UPDATE_KEY")
    [ -z "''${SICKLE_ID:-}" ] || settings+=("PRODUCT_BUNDLE_IDENTIFIER=$SICKLE_ID")
    cd macos
    ${xcodebuild} -project Sickle.xcodeproj -scheme Sickle -configuration ${configuration} \
      -destination 'platform=macOS,arch=arm64' -derivedDataPath "${derived}" -quiet \
      ${arguments} "''${settings[@]}" "''${signing[@]}"
  '';
  xcodeTools = [
    (flutter.sdkFor [ "macos" ])
    pkgs.git
    parts.frameworks
    parts.xcodeproj
  ];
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
      SICKLE_UPDATES="''${SICKLE_UPDATES-${updates.listen}}"
      SICKLE_RELEASES="''${SICKLE_RELEASES-${updates.files}}"
      export SICKLE_RELEASES
      ${xcode "Release" "CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO OTHER_CODE_SIGN_FLAGS=--timestamp build"}
      printf '%s\n' "${app}"
    '';
  };

  build-debug = task {
    about = "Build the Debug Sickle.app, \"Sickle trial\": it answers the SICKLE_SNAPSHOT development hooks, and has a profile of its own, no Dock icon and no window on a screen";
    on = "darwin";
    tools = xcodeTools;
    run = ''
      SICKLE_UPDATES=
      ${xcode "Debug" "build"}
      printf '%s\n' "${derived}/Build/Products/Debug/Sickle.app"
    '';
  };

  trial = task {
    about = "Build Sickle trial and run it out of sight beside the Sickle in use, until it is stopped; SICKLE_TRIAL_PROFILE is the profile it begins with, SICKLE_SNAPSHOT and the variables after it what it does";
    on = "darwin";
    tools = [ parts.build-debug ];
    run = ''
      build-debug >&2
      app="${derived}/Build/Products/Debug/Sickle.app"
      # Not one of the apps that macOS knows and offers.
      /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
        -u "$app" 2>/dev/null || true
      exec "$app/Contents/MacOS/Sickle" "$@"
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
      SICKLE_UPDATES=
      ${xcode "Debug" "test"}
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

  macos-release = task {
    about = "Build dist/sickle-macos.zip for anyone, and for the updates: signed with the Developer ID, notarized and stapled";
    on = "darwin";
    tools = [
      parts.build
      molt
      pkgs.git
    ];
    run = ''
      if [ -n "$(git status --porcelain)" ]; then
        printf '%s\n' 'macos-release: a release is of a commit, and the tree has changes that are in none.' >&2
        exit 1
      fi
      team="$(/usr/bin/sed -n 's/^ *DEVELOPMENT_TEAM: //p' macos/project.yml)"
      build
      # An app that is signed for this Mac alone has no team, and Apple would not take it.
      signature="$(/usr/bin/codesign -dv "${app}" 2>&1)"
      if ! grep -qx "TeamIdentifier=$team" <<<"$signature"; then
        printf '%s\n' "macos-release: the keychain has no Developer ID of the team $team." >&2
        exit 1
      fi
      /usr/bin/codesign --verify --deep --strict "${app}"
      entitlements="$(/usr/bin/codesign -d --entitlements - --xml "${app}" 2>/dev/null)"
      if grep -q get-task-allow <<<"$entitlements"; then
        printf '%s\n' 'macos-release: the app lets others debug it, which Apple refuses.' >&2
        exit 1
      fi
      mkdir -p dist
      molt notarize "${app}" "$team" dist/sickle-macos.zip
      printf '%s\n' "$PWD/dist/sickle-macos.zip"
    '';
  };

  publish-update = task {
    about = "Put the APK of android-release and the app of macos-release into the release of their version on GitHub, signed as updates, and tell every open Sickle; with a folder, only show them there";
    on = "darwin";
    tools = [
      molt
      pkgs.aapt
      pkgs.apksigner
      pkgs.bash
      pkgs.coreutils
      pkgs.curl
      pkgs.gh
      pkgs.git
      pkgs.gnugrep
      pkgs.gnused
    ];
    run = ''
      export SICKLE_SERVICE=${updates.service} SICKLE_RELEASES=${updates.files}
      SICKLE_UPDATE_KEY=${updates.key} SICKLE_SIGNER=${updates.signer} exec bash ${./publish-update.sh} "$@"
    '';
  };

  update-test = task {
    about = "Let a copy of Sickle with an identifier of its own update itself on this Mac, and see that its tabs are there again";
    on = "darwin";
    tools = [
      parts.build
      molt
      inputs.molt.packages.${system}.molt-push
      pkgs.bash
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.python3
    ];
    run = ''
      export UPDATE_TEST_SERVER=${./update-test-server.py} UPDATE_TEST_PROFILE=${./update-test-profile.swift}
      export UPDATE_TEST_ENDING=${inputs.molt}/test/ending.sh
      exec bash ${./update-test.sh}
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
