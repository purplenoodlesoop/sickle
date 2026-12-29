{ pkgs, ... }:
let
  inherit (pkgs) git;
in
{
  tasks.icon = {
    description = "Draw the app icon from macos/icon/icon.swift into macos/Sickle/Resources/Sickle.icns and Android's adaptive icon foreground";
    body = ''
      set -euo pipefail
      cd "$(${git}/bin/git rev-parse --show-toplevel)"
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
