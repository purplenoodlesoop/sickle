{ lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
  copySdk = "${pkgs.rsync}/bin/rsync --archive --copy-unsafe-links --chmod=Du+rwx,Fu+rw";
in
{
  options.sickle.flutterRoot = mkOption {
    type = types.str;
    description = "Shell lines that export a writable copy of the store's Flutter SDK as FLUTTER_ROOT";
  };

  config.sickle.flutterRoot = ''
    FLUTTER_ROOT="''${XDG_CACHE_HOME:-$HOME/.cache}/sickle/flutter/${baseNameOf pkgs.flutter.outPath}"
    export FLUTTER_ROOT
    if [ ! -d "$FLUTTER_ROOT" ]; then
      printf '%s\n' "copying the Flutter SDK into $FLUTTER_ROOT" >&2
      staging="$FLUTTER_ROOT.staging.$$"
      trap 'rm -rf "$staging"' EXIT
      rm -rf "$staging"
      mkdir -p "$staging"
      ${copySdk} '${pkgs.flutter}/' "$staging/"
      rm -f "$staging/bin/dart"
      ln -s cache/dart-sdk/bin/dart "$staging/bin/dart"
      if [ -d "$FLUTTER_ROOT" ]; then
        rm -rf "$staging"
      else
        mv "$staging" "$FLUTTER_ROOT"
      fi
    fi
  '';
}
