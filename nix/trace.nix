{ pkgs, ... }:
let
  inherit (pkgs) coreutils;
in
{
  tasks.trace = {
    description = "Print the timings Sickle recorded for its last Command Bar and Little window openings";
    body = ''
      set -euo pipefail
      file="$HOME/Library/Containers/app.sickle/Data/Library/Application Support/Sickle/trace.log"
      if [ ! -f "$file" ]; then
        printf '%s\n' 'No trace yet: open the Command Bar or a Little window first.' >&2
        exit 1
      fi
      ${coreutils}/bin/tail -n "''${1:-120}" "$file"
    '';
  };
}
