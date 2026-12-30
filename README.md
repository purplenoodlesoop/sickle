<img src="macos/icon/preview.png" width="96" alt="">

# Sickle

A browser that organizes your pages the way Arc does, built on the engine your Mac already has.

- **A sidebar instead of a tab strip.** Favorites are the same everywhere, pinned tabs sit in folders and keep the page they were pinned at, and everything else lives under Today.
- **Spaces.** Each Space has its own pinned tabs, its own Today, and its own colors that the whole window takes on. You can swipe from one to the next.
- **Look without leaving.** Links from a pinned tab open in Peek over the page, links from other apps open in a Little window, and rules send links to the Space they belong to.
- **Side by side.** Arrange two to four pages in a Split View, which appears as one row in the sidebar.
- **One bar for everything.** The Command Bar finds pages, tabs, Spaces, and every action.
- **On WebKit.** On the Mac, Sickle renders pages with the system's engine, as Safari does, and puts idle tabs to sleep. There is also [a measurement against Safari](measurements/latest.md).
- **Private.** Sickle needs no account, sends no telemetry, and blocks ads and trackers from the first launch.
- **Mac and Android.** Both stay in sync through a server you run yourself, which only ever sees sealed changes.

Sickle runs on Macs with Apple silicon and macOS 26 or later, and on Android 10 or later, though Split View, Little windows, Boosts, and your own extensions aren't on Android yet. The browser is still young; passkeys don't work, and it doesn't import anything from other browsers.

## Get it

- **[For the Mac](https://github.com/purplenoodlesoop/sickle/releases/latest/download/sickle-macos.zip)**: open the archive and drag Sickle into Applications.
- **[For Android](https://github.com/purplenoodlesoop/sickle/releases/latest/download/sickle-android.apk)**: open the file on your phone.

From then on, Sickle updates itself. A line at the bottom of the sidebar tells you when a newer version is available, and one click installs it. On an unattended Mac, Sickle installs the update on its own, as long as nothing is playing and nothing would be lost.

## Build it

You need [Nix](https://nixos.org/download/), plus Xcode for the Mac app:

```sh
nix run .#install        # the Mac app, into /Applications
nix run .#android-run    # the Android app, onto the phone that is plugged in
nix flake show           # everything else
```

Building the Android app requires x86-64 Linux, so on any other machine Nix needs an x86-64 Linux [remote builder](https://nix.dev/manual/nix/latest/advanced-topics/distributed-builds). The Mac app is signed with a Developer ID if your keychain has one for the team in `macos/project.yml`, and otherwise only for your own Mac. A Mac app built this way doesn't get updates, and neither does an APK from `android-run`.

## Run the sync server

On NixOS, add this flake to your inputs and enable the module:

```nix
{
  imports = [ inputs.sickle.nixosModules.default ];
  services.sickle-sync.enable = true;
}
```

The server listens on `127.0.0.1:8650` without TLS and stores its database in `/var/lib/sickle-sync`, so put a proxy with a certificate in front of it that forwards gRPC. On other systems, it runs as a single program:

```sh
nix run .#sickle-sync-server -- --database sync.sqlite
```

Once it's running, enter its address in Settings under Sync on your first device, and link your other devices from there with a code or a PIN.

## What is where

| | |
|---|---|
| `core/` | Platform-independent browser logic, in Dart |
| `shell/` | The sidebar, the Command Bar, and settings, in Flutter |
| `macos/` | The Mac app around them, using WebKit and Swift |
| `android/` | The Android app around them, using GeckoView and Kotlin |
| `proto/`, `server/`, `nixos/` | The sync protocol, its server in [Kelp](https://github.com/purplenoodlesoop/kelp), and the NixOS module |
| `website/` | The site, which is itself the browser |
| `measure/`, `measurements/` | The measurement against Safari |

[SPEC.md](SPEC.md) documents what Sickle does in detail, and anything not in it isn't built.

## Working on it

Run `nix fmt` to format the code, `nix flake check` to run every check, and `nix run .#swift-test` to run the Swift tests. For faster Dart checks in the working tree, run `nix run .#dart-check`. Use `nix run .#generate` to write all generated code and `nix run .#deps` to write the lock files.

To test a change on the Mac, `nix run .#trial` builds and launches a separate copy alongside your regular Sickle. It's named Sickle trial, uses its own profile, has no Dock icon, and keeps its windows off every screen. The `SICKLE_SNAPSHOT` variables in `macos/Sickle/App/DevelopmentSnapshot*.swift` drive it and take screenshots.

## Releasing it

The Mac app is built on a Mac and the APK on Linux, both from the same commit, using that commit's timestamp as the build number. The signing keys stay on the releaser's Mac and never go into CI.

```sh
nix run .#macos-release     # dist/sickle-macos.zip, signed with the Developer ID and notarized by Apple
nix run .#android-release   # dist/sickle-android.apk, signed with the key android-key made
nix run .#publish-update    # both into the release of their version on GitHub, signed; then it tells every open Sickle
```

The version number is set in `macos/project.yml` and `shell/pubspec.yaml`, and [molt](https://github.com/purplenoodlesoop/molt) signs updates with two keys, Ed25519 and ML-DSA-65, loaded from `MOLT_KEYS` (which defaults to `~/.config/molt/keys`). If you pass a folder to `publish-update`, it outputs what it would publish there instead, and running `publish-update` again does no harm. Any open Sickle hears about a new release right away over a connection to molt's push service.

To test updates locally, `nix run .#update-test` lets a copy with its own keys update itself from your Mac, and `nix run .#android-update-test -- emulator-5560` does the same for a copy in an emulator.

A fork sets its own push service, address, keys, and certificate in `nix/updates.nix`, and lists the keys again in `macos/project.yml`.

## License

[MIT](LICENSE)
