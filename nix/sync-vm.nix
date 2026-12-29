# The NixOS module on a machine: it takes over the database that an earlier relay left, answers
# behind its port, and has everything again after a restart.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.sickle) syncBefore;

  ask = pkgs.writeShellScript "ask" ''
    ${pkgs.grpcurl}/bin/grpcurl -plaintext -import-path ${../proto} -proto sickle/sync/v1/sync.proto \
      -H "authorization: Bearer $(printf 'a%.0s' $(seq 64))" -d "$2" \
      127.0.0.1:8650 "sickle.sync.v1.Sync/$1"
  '';
in
{
  flake.output.checks = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    sync-vm = pkgs.testers.runNixOSTest {
      name = "sickle-sync";

      nodes.machine = {
        imports = [ ../nixos/sync.nix ];
        services.sickle-sync = {
          enable = true;
          package = config.flake.packages.sickle-sync-server;
        };
        # As it lies on a host that ran the relay before.
        systemd.tmpfiles.rules = [
          "d /var/lib/private 0700 root root -"
          "C /var/lib/private/sickle-sync/sync.sqlite 0644 root root - ${syncBefore}"
        ];
      };

      testScript = ''
        import json

        def pulled(after):
            return json.loads(machine.succeed(f"${ask} Pull '{{\"after\":{after}}}'"))

        machine.wait_for_unit("sickle-sync.service")
        machine.wait_for_open_port(8650)

        before = pulled(0)
        assert before["head"] == "5" and before["snapshot"]["seq"] == "3", before
        assert [change["id"] for change in before["changes"]] == ["four", "five"], before

        machine.succeed("""${ask} Push '{"drafts":[{"id":"six","sealed":"Ng=="}]}'""")
        machine.systemctl("restart sickle-sync.service")
        machine.wait_for_open_port(8650)
        assert [change["id"] for change in pulled(5)["changes"]] == ["six"]
        machine.fail("ss -tlnH sport = :8650 | grep -v 127.0.0.1")
      '';
    };
  };
}
