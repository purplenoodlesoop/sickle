import "dart:async";

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/core/core_port.dart";
import "package:shell/update/store/updater.dart";
import "package:sickle_core/sickle_core.dart" as core;

class FixedCore implements CorePort {
  FixedCore(this.state, [this.pageFacts = core.NativeFacts.none]);

  @override
  core.State state;

  @override
  core.NativeFacts pageFacts;

  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  core.Syncer? get syncer => null;

  @override
  Updater? updater;

  void change(core.State next, [core.NativeFacts? facts]) {
    state = next;
    pageFacts = facts ?? pageFacts;
    _changes.add(null);
  }
}

class Fixture {
  const Fixture._();

  static final at = DateTime.utc(2026, 11, 23, 9);

  static core.Tab tab(String id, [String url = "https://example.com/"]) =>
      core.Tab.opened(id: id, url: url, at: at);

  static core.State home({
    IList<core.Item> pinned = const IListConst([]),
    IList<core.Item> today = const IListConst([]),
    String? selected,
    core.SpaceTheme? theme,
  }) {
    final initial = core.State.initial("home");
    return initial.copyWith(
      spaces: initial.spaces
          .map(
            (s) => s.copyWith(
              pinned: pinned,
              today: today,
              selected: selected,
              theme: theme,
            ),
          )
          .toIList()
          .add(const core.Space(id: "work", name: "Work")),
    );
  }
}
