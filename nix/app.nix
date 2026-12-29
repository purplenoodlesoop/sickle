{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (pkgs) git xcodegen;
  xcodebuild = "/usr/bin/xcodebuild";
  derived = config.sickle.derivedData;

  needsAMac = ''
    set -euo pipefail
    printf '%s\n' 'Sickle is a macOS application and is built with Xcode on a Mac.' >&2
    exit 1
  '';

  onAMac = body: if pkgs.stdenv.hostPlatform.isDarwin then body else needsAMac;

  project = ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)/macos"
    ${xcodegen}/bin/xcodegen generate --quiet
  '';

  # Without the certificate, on another's Mac or in CI, the app is signed for this Mac alone. The hardened
  # runtime would then refuse the frameworks, which no team has signed.
  signing = ''
    signing=()
    team="$(/usr/bin/sed -n 's/^ *DEVELOPMENT_TEAM: //p' macos/project.yml)"
    if ! /usr/bin/security find-identity -v -p codesigning | grep -q "Developer ID Application: .*($team)"; then
      signing=(CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= ENABLE_HARDENED_RUNTIME=NO OTHER_CODE_SIGN_FLAGS=)
    fi
  '';

  build = ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    if ! ${xcodebuild} -version >/dev/null 2>&1; then
      printf '%s\n' 'Xcode does not answer at ${xcodebuild}: install it and point xcode-select at it.' >&2
      exit 1
    fi
    ${lib.getExe config.flake.apps.frameworks}
    ${lib.getExe config.flake.apps.xcodeproj}
    ${signing}
    cd macos
    ${xcodebuild} -project Sickle.xcodeproj -scheme Sickle -configuration Release \
      -destination 'platform=macOS,arch=arm64' -derivedDataPath "${derived}" -quiet \
      CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO OTHER_CODE_SIGN_FLAGS=--timestamp "''${signing[@]}" build
    printf '%s\n' "${derived}/Build/Products/Release/Sickle.app"
  '';

  buildDebug = ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    ${lib.getExe config.flake.apps.frameworks}
    ${lib.getExe config.flake.apps.xcodeproj}
    ${signing}
    cd macos
    ${xcodebuild} -project Sickle.xcodeproj -scheme Sickle -configuration Debug \
      -destination 'platform=macOS,arch=arm64' -derivedDataPath "${derived}" -quiet \
      "''${signing[@]}" build
    printf '%s\n' "${derived}/Build/Products/Debug/Sickle.app"
  '';

  run = ''
    set -euo pipefail
    app="$(${lib.getExe config.flake.apps.build})"
    /usr/bin/open "$app"
  '';

  test = ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    ${lib.getExe config.flake.apps.frameworks}
    ${lib.getExe config.flake.apps.xcodeproj}
    ${signing}
    cd macos
    ${xcodebuild} -project Sickle.xcodeproj -scheme Sickle -configuration Debug \
      -destination 'platform=macOS,arch=arm64' -derivedDataPath "${derived}" -quiet \
      "''${signing[@]}" test
    newest="$(/bin/ls -td "${derived}"/Logs/Test/*.xcresult | head -1)"
    /usr/bin/xcrun xcresulttool get test-results summary --path "$newest" \
      | ${pkgs.jq}/bin/jq -r '"swift tests: \(.passedTests) passed, \(.failedTests) failed"'
  '';
in
{
  options.sickle.derivedData = mkOption {
    type = types.str;
    default = "\${XDG_CACHE_HOME:-$HOME/.cache}/sickle/DerivedData";
    description = "Where Xcode writes its build output, kept outside the folders macOS guards with a prompt, since the test host opens frameworks there";
  };

  config.tasks = {
    xcodeproj = {
      description = "Generate macos/Sickle.xcodeproj from project.yml";
      body = onAMac project;
    };
    build = {
      description = "Build Sickle.app: the shell frameworks, the project, then Xcode";
      body = onAMac build;
    };
    run = {
      description = "Build Sickle.app and open it";
      body = onAMac run;
    };
    build-debug = {
      description = "Build the Debug Sickle.app, the one that answers the SICKLE_SNAPSHOT development hooks";
      body = onAMac buildDebug;
    };
    swift-test = {
      description = "Run the Swift unit tests through Xcode";
      body = onAMac test;
    };
  };
}
