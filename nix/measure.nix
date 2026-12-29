{ config, pkgs, ... }:
let
  inherit (pkgs) git python3;
in
{
  tasks.measure = {
    description = "Measure the built Sickle.app against Safari on this Mac and record it under measurements/";
    body = ''
      set -euo pipefail
      cd "$(${git}/bin/git rev-parse --show-toplevel)"
      app="${config.sickle.derivedData}/Build/Products/Release/Sickle.app"
      if [ ! -d "$app" ]; then
        printf '%s\n' 'measure needs a built app: run nix run .#build first.' >&2
        exit 1
      fi
      ${python3}/bin/python3 -I measure/measure.py --app "$app" --out measurements "$@"
    '';
  };
}
