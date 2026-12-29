# Sickle

A macOS browser on WebKit with Arc's organisation layer. SPEC.md is the source of truth for what is built; MILESTONES.md for the order. Neither changes without the owner's say.

## Working rules

- Work end to end: build, launch the app, drive it, screenshot it, run the Dart and XCTest suites, commit, push to main. No branches, no pull requests, no asking between steps.
- A feature not in SPEC.md is not built. A gap in SPEC.md is raised, not filled by guessing.
- Flutter embedding problems are reported with evidence, not worked around silently.
- Local builds only for now; nothing is deployed anywhere.
- Follow the Flutter, Nix and privacy skills. Swift is formatted by SwiftFormat and linted by SwiftLint; both gate `nix flake check`.
- Commit messages are one plain sentence saying what changed for the user, in the style of the existing history.
