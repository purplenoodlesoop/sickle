import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/space/space_theme.dart";
import "package:sickle_core/src/space/today_items.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/item_tree.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

part "space.freezed.dart";
part "space.g.dart";

enum ArchiveInterval {
  twelveHours(Duration(hours: 12)),
  day(Duration(days: 1)),
  week(Duration(days: 7)),
  month(Duration(days: 30)),
  never(null);

  const ArchiveInterval(this.after);

  final Duration? after;
}

enum Tier { favorites, pinned, today }

enum PeekScope { pinned, all, off }

@freezed
abstract class Space with _$Space {
  const Space._();

  const factory Space({
    required String id,
    required String name,
    @Default("circle") String icon,
    @Default(ArchiveInterval.day) ArchiveInterval archiveAfter,
    @Default(IListConst([])) IList<Item> pinned,
    @TodayItems() @Default(IListConst([])) IList<Item> today,
    String? selected,
    double? sidebarWidth,
    @Default(false) bool archived,
    @Default(PeekScope.pinned) PeekScope peek,
    SpaceTheme? theme,
    @JsonKey(name: "private") @Default(false) bool isPrivate,
  }) = _Space;

  factory Space.incognito(String id) => Space(
    id: id,
    name: "Incognito",
    isPrivate: true,
    theme: SpaceTheme.incognito,
    peek: PeekScope.off,
    archiveAfter: ArchiveInterval.never,
  );

  factory Space.fromJson(Map<String, Object?> json) => _$SpaceFromJson(json);

  IList<Tab> get todayTabs => today.allTabs;

  IList<Tab> get tabs => pinned.allTabs.addAll(today.allTabs);

  Split? split(String id) => pinned.split(id) ?? today.split(id);

  Split? splitContaining(String pane) =>
      pinned.splitContaining(pane) ?? today.splitContaining(pane);

  Tab? tab(String id) => pinned.tab(id) ?? today.tab(id);

  Tier? tierOf(String id) {
    if (pinned.containsTab(id) || pinned.split(id) != null) {
      return Tier.pinned;
    }
    if (today.containsTab(id) || today.split(id) != null) {
      return Tier.today;
    }
    return null;
  }

  Space updatingSplit(String id, Split Function(Split) transform) => copyWith(
    pinned: pinned.updatingSplit(id, transform),
    today: today.updatingSplit(id, transform),
  );

  Space updatingTab(String id, Tab Function(Tab) transform) => copyWith(
    pinned: pinned.updatingTab(id, transform),
    today: today.updatingTab(id, transform),
  );

  Space removingTab(String id) => copyWith(
    pinned: pinned.removingTab(id),
    today: today.removingTab(id),
    selected: selected == id ? null : selected,
  );

  Space revealing(String id) => copyWith(pinned: pinned.revealing(id));

  Space themed(SpaceTheme? theme) => copyWith(theme: theme);

  Space peeking(PeekScope scope) => copyWith(peek: scope);

  Space withPinned(IList<Item> pinned) => copyWith(pinned: pinned);

  Space withToday(IList<Item> today) => copyWith(today: today);

  Space selecting(String? id) => copyWith(selected: id);

  Space renamed(String name) => copyWith(name: name);

  Space withIcon(String icon) => copyWith(icon: icon);

  Space archivingAfter(ArchiveInterval interval) =>
      copyWith(archiveAfter: interval);

  Space withSidebarWidth(double? width) => copyWith(sidebarWidth: width);

  Space withArchived({required bool archived}) => copyWith(archived: archived);

  String? mostRecent({required ISet<String>? among, required String except}) {
    final candidates = pinned.recency
        .addAll(today.recency)
        .where((r) => r.id != except && (among?.contains(r.id) ?? true));
    if (candidates.isEmpty) {
      return null;
    }
    return candidates.reduce((a, b) => b.at.isAfter(a.at) ? b : a).id;
  }
}
