{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs) rsync;
in
{
  tasks.install = {
    description = "Build the Release Sickle.app and copy it over /Applications/Sickle.app; a running Sickle notices and offers to restart into it";
    body = ''
      set -euo pipefail
      ${lib.getExe config.flake.apps.build} >&2
      app="${config.sickle.derivedData}/Build/Products/Release/Sickle.app"
      ${rsync}/bin/rsync -a --delete "$app/" /Applications/Sickle.app/
      printf '%s\n' 'Installed /Applications/Sickle.app'
    '';
  };
}
