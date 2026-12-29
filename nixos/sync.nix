own:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    mkIf
    types
    ;
  cfg = config.services.sickle-sync;
in
{
  options.services.sickle-sync = {
    enable = mkEnableOption "Sickle's sync relay, which stores and forwards sealed changes between linked devices";

    package = mkOption {
      type = types.package;
      default = (own pkgs).sickle-sync-server;
      defaultText = lib.literalMD "that of this flake";
      description = "The sickle-sync-server package to run.";
    };

    host = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "Address the relay listens on; a reverse proxy in front terminates TLS and forwards HTTP/2 to it.";
    };

    port = mkOption {
      type = types.port;
      default = 8650;
      description = "Port the relay listens on.";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.sickle-sync = {
      description = "Sickle sync relay";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} --host ${cfg.host} --port ${toString cfg.port} --database /var/lib/sickle-sync/sync.sqlite";
        DynamicUser = true;
        StateDirectory = "sickle-sync";
        Restart = "on-failure";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        NoNewPrivileges = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        RestrictNamespaces = true;
        LockPersonality = true;
        SystemCallArchitectures = "native";
      };
    };
  };
}
