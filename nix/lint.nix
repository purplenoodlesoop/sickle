{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.sickle) swiftlint;
  inherit (lib.fileset) toSource unions;

  root = ../.;

  sourceOf =
    parts:
    toSource {
      inherit root;
      fileset = unions parts;
    };
in
{
  flake.output.checks = {
    kotlin-lint = pkgs.runCommandLocal "kotlin-lint" { } ''
      cd ${
        sourceOf [
          (root + "/android/app/src")
          (root + "/.editorconfig")
        ]
      }
      ${pkgs.ktlint}/bin/ktlint --relative 'android/**/*.kt' '!**/*.g.kt'
      touch $out
    '';
  }
  # Nixpkgs has SwiftLint for the Mac alone.
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    swift-lint = pkgs.runCommandLocal "swift-lint" { } ''
      cd ${
        sourceOf [
          (root + "/macos/Sickle")
          (root + "/.swiftlint.yml")
        ]
      }
      ${swiftlint}/bin/swiftlint lint --strict --quiet --no-cache macos/Sickle
      touch $out
    '';
  };
}
