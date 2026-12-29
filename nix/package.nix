{ config, pkgs, ... }:
let
  inherit (pkgs) git;
  app = "${config.sickle.derivedData}/Build/Products/Release/Sickle.app";
  locate = ''
    set -euo pipefail
    cd "$(${git}/bin/git rev-parse --show-toplevel)"
    if [ ! -d "${app}" ]; then
      printf '%s\n' 'needs a built app: run nix run .#build first.' >&2
      exit 1
    fi
    version="$(/usr/bin/defaults read "${app}/Contents/Info.plist" CFBundleShortVersionString)"
    sha="$(${git}/bin/git rev-parse --short HEAD)"
    mkdir -p dist
    zip="dist/Sickle-$version-$sha.zip"
  '';
  archive = ''
    rm -f "$zip"
    /usr/bin/ditto -c -k --keepParent "${app}" "$zip"
    printf '%s\n' "$zip"
  '';
in
{
  tasks.package = {
    description = "Zip the built Release Sickle.app into dist/ after checking its Developer ID signature";
    body = ''
      ${locate}
      /usr/bin/codesign --verify --deep --strict "${app}"
      if /usr/bin/codesign -d --entitlements :- "${app}" 2>/dev/null | grep -q get-task-allow; then
        printf '%s\n' 'the app still carries get-task-allow: rebuild with nix run .#build.' >&2
        exit 1
      fi
      ${archive}
    '';
  };

  tasks.notarize = {
    description = "Send the packaged app to Apple's notary service with the sickle keychain profile, staple the ticket and zip again";
    body = ''
      ${locate}
      ${archive}
      /usr/bin/xcrun notarytool submit "$zip" --keychain-profile sickle --wait
      /usr/bin/xcrun stapler staple "${app}"
      ${archive}
      /usr/sbin/spctl -a -vv "${app}"
    '';
  };
}
