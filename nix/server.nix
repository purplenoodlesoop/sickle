# The sync relay in server/, built by Kelp.
{
  config,
  kelp,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (lib.fileset) toSource unions;
  inherit (kelp.inputs.nixpkgs.legacyPackages.${system}) go protobuf;
  tools = kelp.packages.${system};

  root = ../.;
  name = "sickle-sync-server";

  protoSource = toSource {
    root = root + "/proto";
    fileset = root + "/proto";
  };

  project = kelp.lib.project {
    src = ../server;
    main.${name} = "Main";
    systems = [ system ];
    testFiles.before = config.sickle.syncBefore;
  };

  # A program names Go's own sources, for the lines of a crash, and a host would download all of Go
  # for them.
  server =
    pkgs.runCommandLocal name
      {
        nativeBuildInputs = [ pkgs.removeReferencesTo ];
        disallowedReferences = [ go ];
        meta = {
          description = "Sickle's sync relay, which stores and forwards sealed changes between linked devices";
          license = lib.licenses.mit;
          mainProgram = name;
        };
      }
      ''
        install -D ${project.packages.${system}.${name}}/bin/${name} "$out/bin/${name}"
        remove-references-to -t ${go} "$out/bin/${name}"
      '';

  messages =
    pkgs.runCommandLocal "sickle-sync-messages"
      {
        nativeBuildInputs = [
          protobuf
          tools.kelp
          tools.protoc-gen-kelp
        ];
      }
      ''
        mkdir "$out"
        protoc -I ${protoSource} --kelp_out="$out" sickle/sync/v1/sync.proto
        kelp fmt "$out"
      '';

  bufSource = toSource {
    inherit root;
    fileset = unions [
      (root + "/buf.yaml")
      (root + "/proto")
    ];
  };
in
{
  options.sickle.syncBefore = lib.mkOption {
    type = lib.types.package;
    description = "A database with invented data as an earlier relay left it, whose columns have types of other names";
  };

  config = {
    sickle.syncBefore =
      pkgs.runCommandLocal "sickle-sync-before.sqlite" { nativeBuildInputs = [ pkgs.sqlite ]; }
        ''
          sqlite3 "$out" < ${../server/before.sql}
        '';

    flake.packages.${name} = server;

    # What takes long has a job of its own in CI.
    ci.parts = {
      dart = [
        "core"
        "shell"
      ];
      machines = lib.optional pkgs.stdenv.hostPlatform.isLinux "sync-vm";
    };

    # nix build .#check, .#test.<Module> and .#doc, as in every project of Kelp.
    flake.output.legacyPackages = project.legacyPackages.${system};

    flake.output.checks =
      lib.mapAttrs' (check: lib.nameValuePair "server-${check}") project.checks.${system}
      // {
        ${name} = server;

        server-messages = pkgs.runCommandLocal "server-messages-check" { } ''
          diff -ru ${../server/Sickle} ${messages}/Sickle || {
            echo "the contract changed: nix run .#server-messages"
            exit 1
          }
          touch "$out"
        '';

        proto-check = pkgs.runCommandLocal "proto-check" { nativeBuildInputs = [ pkgs.buf ]; } ''
          cd ${bufSource}
          export HOME="$TMPDIR"
          buf lint
          buf format --diff --exit-code
          touch $out
        '';
      };

    tasks = {
      sync-server = {
        description = "Run Sickle's sync relay locally, its database under the given path, on port 8650";
        body = ''
          set -euo pipefail
          exec ${lib.getExe config.flake.packages.${name}} --database "''${1:-$PWD/sync.sqlite}" "''${@:2}"
        '';
      };

      server-messages = {
        description = "Write server/Sickle/ from the contract in proto/";
        body = ''
          set -euo pipefail
          cd "$(${pkgs.git}/bin/git rev-parse --show-toplevel)/server"
          rm -rf Sickle
          cp -R ${messages}/. .
          chmod -R u+w Sickle
        '';
      };

      server-deps = {
        description = "Bring the server's go.mod, go.sum and vendor.hash up to date with its imports";
        body = ''
          set -euo pipefail
          cd "$(${pkgs.git}/bin/git rev-parse --show-toplevel)/server"
          ${project.apps.${system}.deps.program}
        '';
      };

      server-fmt = {
        description = "Format the server's Kelp in place";
        body = ''
          set -euo pipefail
          ${lib.getExe tools.kelp} fmt "$(${pkgs.git}/bin/git rev-parse --show-toplevel)/server"
        '';
      };
    };
  };
}
