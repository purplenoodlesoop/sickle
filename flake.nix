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
    core-flake.url = "github:purplenoodlesoop/core-flake";
    # The release whose Swift toolchain builds on macOS, for SwiftFormat and SwiftLint.
    nixpkgs-swift.url = "github:NixOS/nixpkgs/nixos-25.05";
    # How the apps update themselves, and the program that notarizes and signs their releases.
    molt = {
      url = "github:purplenoodlesoop/molt";
      inputs.core-flake.follows = "core-flake";
    };
  };

  outputs =
    inputs:
    inputs.core-flake.lib.project {
      inherit inputs;
      parts = [
        ./nix/sync.nix
        ./nix/dart.nix
        ./nix/macos.nix
        ./nix/android.nix
        ./nix/website.nix
      ];
      nixos = ./nixos/sync.nix;
      format = pkgs: {
        swift = {
          files = "*.swift";
          run = "swiftformat --quiet";
          tools = [ inputs.nixpkgs-swift.legacyPackages.${pkgs.stdenv.hostPlatform.system}.swiftformat ];
          rules = [ ".swiftformat" ];
        };
        # It is the linter too, and refuses what it cannot mend.
        kotlin = {
          files = "*.kt";
          run = "ktlint --format --relative '!**/*.g.kt'";
          tools = [ pkgs.ktlint ];
          rules = [ ".editorconfig" ];
        };
        python = {
          files = "*.py";
          run = "ruff format --no-cache";
          tools = [ pkgs.ruff ];
        };
      };
    };
}
