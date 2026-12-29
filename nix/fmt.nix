{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs) git nixfmt;
  inherit (lib.fileset) toSource unions;
  inherit (config.sickle) flutterRoot swiftformat;

  root = ../.;

  source = toSource {
    inherit root;
    fileset = unions [
      (root + "/flake.nix")
      (root + "/nix")
      (root + "/nixos")
      (root + "/macos/Sickle")
      (root + "/.swiftformat")
      (root + "/measure")
    ];
  };

  formatNix = arguments: "${nixfmt}/bin/nixfmt ${arguments} flake.nix nix/*.nix nixos/*.nix";
  formatPython = arguments: "${pkgs.ruff}/bin/ruff format --no-cache ${arguments} measure";
  formatSwift = arguments: "${swiftformat}/bin/swiftformat ${arguments} macos/Sickle";
in
{
  flake.output.checks.fmt-check = pkgs.runCommandLocal "fmt-check" { } ''
    cd ${source}
    ${formatNix "--check"}
    ${formatSwift "--lint"}
    ${formatPython "--check"}
    touch $out
  '';

  tasks.fmt = {
    description = "Format the Nix, the Swift, the Kelp, the Kotlin and the Dart in place";
    body = ''
      set -euo pipefail
      cd "$(${git}/bin/git rev-parse --show-toplevel)"
      ${formatNix ""}
      ${formatSwift ""}
      ${formatPython ""}
      ${lib.getExe config.flake.apps.server-fmt}
      ${pkgs.ktlint}/bin/ktlint --format --relative 'android/**/*.kt' '!**/*.g.kt'
      ${flutterRoot}
      "$FLUTTER_ROOT/bin/dart" format core/lib core/test shell/lib shell/test
    '';
  };
}
