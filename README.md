<img src="macos/icon/preview.png" width="96" alt="">

# Sickle

A browser that keeps your pages in order: Arc's way of organising them, on the engine your Mac already has.

- **A sidebar instead of a tab strip.** Favorites are the same everywhere, pinned tabs sit in folders and keep the page they were pinned at, and everything else is under Today.
- **Spaces.** Each has its own pinned tabs, its own Today and its own colours, which the whole window takes on. Swipe from one to the next.
- **Look without leaving.** A link from a pinned tab opens in Peek, over the page. A link from another app opens in a Little window. Rules send a link to the Space it belongs to.
- **Side by side.** Two to four pages in one Split View, which is one row in the sidebar.
- **One bar for everything.** The Command Bar finds pages, tabs, Spaces and every action.
- **On WebKit.** On the Mac, pages are drawn by the system's engine, as in Safari, and a tab left alone goes to sleep. There is [a measurement against Safari](measurements/latest.md).
- **Private.** No account and no telemetry. Ads and trackers are blocked from the first launch.
- **On the Mac and on Android**, in sync through a server of your own, which only ever sees sealed changes.

It runs on Macs with Apple silicon and macOS 26 or later, and on Android 10 or later, where Split View, Little windows and extensions of your own are missing so far. It's young. There is no download yet, passkeys don't work, and it brings nothing over from another browser.

## Build it

With [Nix](https://nixos.org/download/), and Xcode for the Mac app:

```sh
nix run .#install        # the Mac app, into /Applications
nix run .#android-run    # the Android app, onto the phone that is plugged in
nix flake show           # everything else
```

The Android app is built on x86-64 Linux: on another machine, Nix needs such a one as a [remote builder](https://nix.dev/manual/nix/latest/advanced-topics/distributed-builds). The Mac app is signed with a Developer ID when your keychain has one for the team in `macos/project.yml`, and otherwise for your own Mac alone.

## Run the sync server

On NixOS, with this flake among your inputs:

```nix
{
  imports = [ inputs.sickle.nixosModules.default ];
  services.sickle-sync.enable = true;
}
```

It listens on `127.0.0.1:8650`, without TLS, and keeps its database in `/var/lib/sickle-sync`. Put a proxy with a certificate in front that passes gRPC on. Elsewhere it is one program:

```sh
nix run .#sickle-sync-server -- --database sync.sqlite
```

Then type its address under Settings, Sync, on the first device, and link the others from there with a code or a PIN.

## What is where

| | |
|---|---|
| `core/` | What decides how Sickle behaves, in Dart, without a platform |
| `shell/` | The sidebar, the Command Bar and the settings, in Flutter |
| `macos/` | The Mac app around them, on WebKit, in Swift |
| `android/` | The Android app around them, on GeckoView, in Kotlin |
| `proto/`, `server/`, `nixos/` | The sync protocol, its server in [Kelp](https://github.com/purplenoodlesoop/kelp), and the NixOS module |
| `website/` | The site, which is itself the browser |
| `measure/`, `measurements/` | The measurement against Safari |

[SPEC.md](SPEC.md) says what Sickle does, down to the details. A feature that isn't in there isn't built.

## Working on it

`nix fmt` formats, `nix flake check` runs every check, and `nix run .#swift-test` the tests in Swift. `nix run .#generate` writes all generated code, and `nix run .#deps` the lock files. The Dart checks are quicker in the working tree, with `nix run .#dart-check`.

## Licence

[MIT](LICENSE)
