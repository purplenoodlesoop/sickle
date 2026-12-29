{ config, pkgs, ... }:
{
  flake.shell = [
    pkgs.flutter
    pkgs.xcodegen
    config.sickle.swiftformat
    config.sickle.swiftlint
    pkgs.git
  ];
}
