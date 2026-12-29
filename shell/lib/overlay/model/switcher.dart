import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:shell/bridge/sidebar.g.dart";

part "switcher.freezed.dart";

@freezed
abstract class Switcher with _$Switcher {
  const Switcher._();

  const factory Switcher({
    required bool open,
    @Default(IListConst([])) IList<TabView> tabs,
    @Default(0) int index,
  }) = _Switcher;

  static const closed = Switcher(open: false);

  factory Switcher.opened(IList<TabView> all, int step) {
    final current = all.where((t) => t.selected).toIList();
    final others = all
        .where((t) => !t.selected && t.live)
        .toIList()
        .sort((a, b) => b.activatedAtMillis.compareTo(a.activatedAtMillis));
    return Switcher(open: true, tabs: current + others).stepped(step);
  }

  TabView? get chosen => tabs.isEmpty ? null : tabs[index];

  Switcher stepped(int by) =>
      copyWith(index: tabs.isEmpty ? 0 : (index + by) % tabs.length);

  Switcher without(String id) {
    final rest = tabs.where((t) => t.id != id).toIList();
    return copyWith(
      tabs: rest,
      index: rest.isEmpty ? 0 : index.clamp(0, rest.length - 1),
    );
  }
}
