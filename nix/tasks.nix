{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs) git nix;
in
{
  tasks.check = {
    description = "Run the whole gate: the flake's checks and the Swift tests";
    body = ''
      set -euo pipefail
      cd "$(${git}/bin/git rev-parse --show-toplevel)"
      ${nix}/bin/nix flake check --print-build-logs
      ${lib.getExe config.flake.apps.swift-test}
    '';
  };
}
