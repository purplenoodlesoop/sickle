{
  description = "Sickle, a macOS browser on WebKit with Arc's organisation layer.";

  # Kelp and Go's standard library come compiled from here.
  nixConfig = {
    extra-substituters = [ "https://kelp.cachix.org" ];
    extra-trusted-public-keys = [
      "kelp.cachix.org-1:GgImd5oMm+wrKKQp8CZoYwxRtiYiahs4z9EBu0Wxf9M="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-swift.url = "github:NixOS/nixpkgs/nixos-25.05";
    core-flake = {
      url = "github:purplenoodlesoop/core-flake/3e5c912f41d931113b1e507e54f2029582bdcd0c";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kelp.url = "github:purplenoodlesoop/kelp/v0.2.1";
    # Oneofs as sealed classes, enums as Dart enums. Follows nothing: its patch
    # is tested with its own pins.
    protoc-gen-dart-adt.url = "github:purplenoodlesoop/protoc-gen-dart-adt";
  };

  outputs =
    {
      self,
      core-flake,
      nixpkgs,
      nixpkgs-swift,
      kelp,
      protoc-gen-dart-adt,
      ...
    }:
    core-flake.lib.evalFlake {
      specialArgs = {
        inherit
          kelp
          nixpkgs
          nixpkgs-swift
          protoc-gen-dart-adt
          ;
      };
      perSystem.imports = [
        core-flake.nixosModules.tasks
        core-flake.nixosModules.ci
        ./nix/swift.nix
        ./nix/flutter.nix
        ./nix/android.nix
        ./nix/dart.nix
        ./nix/app.nix
        ./nix/fmt.nix
        ./nix/lint.nix
        ./nix/shell.nix
        ./nix/measure.nix
        ./nix/install.nix
        ./nix/package.nix
        ./nix/trace.nix
        ./nix/icon.nix
        ./nix/tasks.nix
        ./nix/server.nix
        ./nix/sync-vm.nix
        ./nix/website.nix
      ];
      topLevel.nixosModules = rec {
        sync =
          { lib, pkgs, ... }:
          {
            imports = [ ./nixos/sync.nix ];
            services.sickle-sync.package =
              lib.mkDefault
                self.packages.${pkgs.stdenv.hostPlatform.system}.sickle-sync-server;
          };
        default = sync;
      };
    };
}
