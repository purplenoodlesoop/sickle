---
title: Run the server
order: 2
---

# Run the server

Sync needs a server that all your devices reach. It keeps sealed changes in one SQLite file and hands them on. It can’t read them.

## On NixOS

Add the flake to your inputs, and its module to your machine:

```nix
{
  imports = [ inputs.sickle.nixosModules.default ];
  services.sickle-sync.enable = true;
}
```

| Option                      | Without it  |
| --------------------------- | ----------- |
| `services.sickle-sync.host` | `127.0.0.1` |
| `services.sickle-sync.port` | `8650`      |

The database is `/var/lib/sickle-sync/sync.sqlite`. Back it up as you do your other files.

The server speaks gRPC without TLS and listens on the machine itself. Put a proxy with a certificate in front, one that passes HTTP/2 on. With nginx:

```nix
services.nginx = {
  enable = true;
  virtualHosts."sync.example.org" = {
    enableACME = true;
    forceSSL = true;
    locations."/".extraConfig = ''
      grpc_pass grpc://127.0.0.1:8650;
      client_max_body_size 64m;
    '';
  };
};
```

## Anywhere else

```
nix run github:purplenoodlesoop/sickle#sickle-sync-server -- --database sync.sqlite
```

`--host` and `--port` say where it listens.

## Link your devices

1. On the first device, open Settings, then Sync. Type the server’s address and choose Start syncing.
2. There, choose Link a device. It shows a code to scan and a PIN of four digits.
3. On the next device, scan the code, or type the address and the PIN.

A PIN is good for two minutes and three tries.

## What it can see

The server knows a group by a name that follows from your key, and a device by a random one. It sees how many devices there are, when each was last there, and the time and length of each change.

It can lose your changes, hold them back, or stop. It can’t read them, or make one up that your devices would take.
