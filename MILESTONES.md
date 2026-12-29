# Milestones

The order in which Sickle was built. All but the last section is done. Each milestone ends with the app building, launching, and its features verified in the running app. Nothing in a later milestone starts before the earlier one is done.

## 0. Spike: Flutter inside AppKit

An AppKit window with a WKWebView on the right and an embedded Flutter pane on the left, built through XcodeGen and the Nix tasks. Idle power and memory of the empty app measured against an empty Safari window. Outcome reported before milestone 1; if Flutter cannot be embedded or idles badly, the sidebar technology is decided then.

## 1. Daily-usable core

Windows (one Space each), sidebar with Favorites, Pinned, Today and folders, Spaces with switcher and swipe, tab tiers with home URL and rename, auto-archiving with the archive list, discarding with dimmed tabs, JSON state files, Command Bar (URLs, web search with suggestions, open and archived tabs, history, Spaces, actions), rebindable shortcuts, downloads tray, tab preview on hover, localhost tabs, copy as list.

At the end of this milestone the browser replaces Arc for daily use.

## 2. Windows and routing

Peek, Little window as the external-link target, Split View, Air Traffic Control with its toast and undo.

## 3. Appearance and media

Themes per Space, Boosts with the visual editor and the payment-page rule, media control rows, picture-in-picture on tab leave, autoplay blocking, media keys.

## 4. Privacy and translation

Content-rule blocking from EasyList and EasyPrivacy with daily refresh, per-site toggle and global pause, custom rules. Whole-page on-device translation.

## 5. Measurement

The per-release measurement against Safari from SPEC.md section 8, scripted and recorded in the repo.

## 6. Extensions

WebExtensions on WebKit's runtime: tab and window adapters, popups beside the sidebar, the permission sheet, install from a Chrome Web Store link or a local package, the Add to Sickle button on the store page, daily updates, the Extensions settings card. Verified by installing five extensions from the Chrome Web Store.

## 7. One core in Dart

Everything that decides how Sickle behaves moves from Swift into `core/`, a pure Dart package, so Android and Linux reuse it whole. Swift keeps only what macOS owns. Done in steps, the Mac app built, verified and installed after each:

1. The core package with the State, actions, reducer and effects, the tier, folder, Space, Split View and archive rules, ported with their tests. The Swift reducer's tests become shared fixtures, action scripts with the state they must give, which both sides run and must agree on.
2. The profile's files read and written by the core in today's format, round-tripped against a real profile.
3. Routing rules, Boost matching, content-rule merging and the Command Bar's index in the core.
4. The engine layout on macOS decided by a measured prototype: one Flutter engine drawing every window and the overlay, or one headless engine owning the state with view engines beside it; launch time and memory against today's.
5. The switch: the core owns the state on macOS. Swift reports events as actions, carries out effects, and reads a projection for its synchronous answers. Swift's model and reducer are deleted. Launch time and memory no worse than before, measured.
6. The sidebar and Command Bar read the core's stores directly, and the slices and search index Swift builds from its copy go.

## 8. Android

A native Android layer over the core and the Flutter interface, on GeckoView: the bottom bar and its sheet in place of the sidebar, the address field's search in place of the Command Bar, long presses in place of hover and right-click. Without Little windows, Split View and Boosts for now, and without sync. Peek opens in a half-height sheet, uBlock Origin is bundled for ad blocking, and tablets use the phone layout. Built and driven in an emulator, and installed on a phone over wireless debugging. In steps, each built, driven and installed:

1. The Android toolchain in the flake (SDK under its accepted licence, JDK, Gradle, an emulator image) and an `android/` app showing GeckoView full screen under a Flutter bottom bar.
2. The core on Android: the profile in the app's storage, changes sent as events, the core's loaded pages kept as GeckoView sessions, and the page facts reported back.
3. The bottom bar and its sheet: Spaces, Favorites, Pinned, Today, folders, the archive and the private Space; swiping between tabs; long-press menus.
4. The address field's search, Peek and history.
5. uBlock Origin, the default-browser role with the routing rules, downloads, the media notification and settings.

## 9. Sync

Accountless, end-to-end encrypted sync through a server of the user's own, linking devices by QR code or a four-digit PIN, the phone with a Mobile Space of its own, as SPEC section 7.2 says. In steps, each built, verified and installed on the Mac and a phone:

1. The core's synced changes: which events are shared and which stay on the device, applied in the server's order with unsent local changes replayed on top, and snapshots; tested in Dart.
2. The server: a `server/` package over gRPC and SQLite, its protocol shared with the Dart side, a NixOS module and its checks in the flake, and a task that runs it locally.
3. Sealing and linking: the group key, encryption of every change and snapshot, the QR code, the PIN with its password-authenticated key exchange and its three tries.
4. Sync on the Mac and Android: the Sync settings, linking screens with the phone scanning the QR code, live updates, the Mobile Space, unlinking with the key changed.
5. The server deployed, two devices linked through it, and changes verified both ways.

## Later

Linux, over the same core. Signing in CI, notarisation, Sparkle. Hosted shares via the backend. Extension keyboard commands and context-menu items.
