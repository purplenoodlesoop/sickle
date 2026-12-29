---
title: Build it
order: 1
---

# Build it

Everything is a task of the flake. You need [Nix](https://nixos.org/download/) with flakes, and for the Mac app Xcode, which only Apple can give you.

```
git clone https://github.com/purplenoodlesoop/sickle
cd sickle
nix flake show
```

The last line lists everything there is.

## The Mac app

It needs Apple silicon and macOS 26 or later.

| What                                  | Task                   |
| ------------------------------------- | ---------------------- |
| Build it and open it                  | `nix run .#run`        |
| Build it and put it into Applications | `nix run .#install`    |
| Run the Swift tests                   | `nix run .#swift-test` |

The app is signed with a Developer ID when your keychain has one for the team in `macos/project.yml`. Without it, it’s signed for your own Mac, and has no updates.

## The Android app

| What                                                             | Task                         |
| ---------------------------------------------------------------- | ---------------------------- |
| Build an APK for yourself                                        | `nix run .#android-build`    |
| Build it, install it on the phone that’s plugged in, and open it | `nix run .#android-run`      |
| Start an emulator for it                                         | `nix run .#android-emulator` |

An APK you build is signed with a key of your machine. Android won’t put it over the one from [the downloads](/get), nor the other way round, and it has no updates.

It’s built on x86-64 Linux. On another machine, Nix needs such a one as a [remote builder](https://nix.dev/manual/nix/latest/advanced-topics/distributed-builds). The first build fetches the Android SDK, which is large.

## Releasing it

| What                                                             | Task                        |
| ---------------------------------------------------------------- | --------------------------- |
| The Mac app, signed with a Developer ID and notarized by Apple   | `nix run .#macos-release`   |
| The APK, signed with the key of the releases                     | `nix run .#android-release` |
| Both into the release of their version, and word to every Sickle | `nix run .#publish-update`  |

Sickle updates itself with [molt](https://github.com/purplenoodlesoop/molt). A fork names its own push service, address, keys and certificate in `nix/updates.nix` and `macos/project.yml`.

## Before you send a change

`nix flake check` runs every check, and `nix run .#swift-test` the tests in Swift. Formatting is `nix fmt`.
