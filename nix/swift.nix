{
  lib,
  nixpkgs-swift,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  swiftPkgs = nixpkgs-swift.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.sickle = {
    swiftformat = mkOption {
      type = types.package;
      description = "SwiftFormat, from the nixpkgs release whose Swift toolchain builds on macOS";
    };
    swiftlint = mkOption {
      type = types.package;
      description = "SwiftLint, from the same release";
    };
  };

  config.sickle = {
    inherit (swiftPkgs) swiftformat swiftlint;
  };
}
