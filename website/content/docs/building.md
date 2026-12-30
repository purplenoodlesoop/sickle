---
title: Build it
order: 1
---

# Build it

Every task lives in the flake. You need [Nix](https://nixos.org/download/) with flakes enabled, and for the Mac app you also need Xcode, which only Apple can give you.

```
git clone https://github.com/purplenoodlesoop/sickle
cd sickle
nix flake show
```

The last line lists everything there is.

## The Mac app

It needs Apple silicon and macOS 26 or later.

| What                             | Task                   |
| -------------------------------- | ---------------------- |
| Build and open it                | `nix run .#run`        |
| Build and put it in Applications | `nix run .#install`    |
| Run the Swift tests              | `nix run .#swift-test` |

The app is signed with a Developer ID if your keychain has one for the team in `macos/project.yml`. Without one, it’s signed for your own Mac and doesn’t get updates.

## The Android app

| What                                                      | Task                         |
| --------------------------------------------------------- | ---------------------------- |
| Build an APK for yourself                                 | `nix run .#android-build`    |
| Build it, install it on the plugged-in phone, and open it | `nix run .#android-run`      |
| Start an emulator for it                                  | `nix run .#android-emulator` |

An APK you build is signed with a key on your machine. Android won’t install it over the one from [the downloads page](/get) or the other way around, and it doesn’t get updates.

The Android build runs on x86-64 Linux, so on any other machine Nix needs an x86-64 Linux [remote builder](https://nix.dev/manual/nix/latest/advanced-topics/distributed-builds). The first build fetches the Android SDK, which is large.

## Releasing it

| What                                                                  | Task                        |
| --------------------------------------------------------------------- | --------------------------- |
| Build the Mac app, signed with a Developer ID and notarized by Apple  | `nix run .#macos-release`   |
| Build the APK, signed with the release key                            | `nix run .#android-release` |
| Publish both to the release for their version and notify every Sickle | `nix run .#publish-update`  |

Sickle updates itself with [molt](https://github.com/purplenoodlesoop/molt). A fork sets its own push service, address, keys, and certificate in `nix/updates.nix` and `macos/project.yml`.

## Before you send a change

`nix flake check` runs every check, `nix run .#swift-test` runs the Swift tests, and `nix fmt` handles formatting.
