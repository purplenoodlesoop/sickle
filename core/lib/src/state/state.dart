import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/settings/settings.dart";
import "package:sickle_core/src/space/space.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/tab/item_tree.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

part "state.freezed.dart";

@freezed
abstract class State with _$State {
  const State._();

  const factory State({
    @Default(IListConst([])) IList<Space> spaces,
    @Default(IListConst([])) IList<Tab> favorites,
    @Default(IListConst([])) IList<ArchivedTab> archive,
    @Default(Settings.standard) Settings settings,
    @Default(Session.empty) Session session,
    @Default(IMapConst({})) IMap<String, KeyCombo> shortcuts,
    @Default(IListConst([])) IList<Rule> rules,
    @Default(IListConst([])) IList<HistoryEntry> history,
    @Default(ISetConst({})) ISet<String> loaded,
  }) = _State;

  static const empty = State();

  factory State.initial(String spaceId) => State(
    spaces: IList([Space(id: spaceId, name: "Personal", icon: "sparkles")]),
    session: Session(openSpaces: IList([spaceId]), activeSpace: spaceId),
  );

  IList<String> selectionOrder(Space space) => favorites
      .map((tab) => tab.id)
      .toIList()
      .addAll(space.pinned.selectableIds)
      .addAll(space.today.selectableIds);

  Space? space(String id) => spaces.where((s) => s.id == id).firstOrNull;

  Space? spaceContaining(String tab) => spaces
      .where((s) => s.tab(tab) != null || s.split(tab) != null)
      .firstOrNull;

  Tab? tab(String id) =>
      favorites.where((t) => t.id == id).firstOrNull ??
      spaceContaining(id)?.tab(id);

  Tier? tierOf(String id) {
    if (favorites.any((t) => t.id == id)) {
      return Tier.favorites;
    }
    return spaces.map((s) => s.tierOf(id)).nonNulls.firstOrNull;
  }

  Split? split(String id) =>
      spaces.map((s) => s.split(id)).nonNulls.firstOrNull;

  Split? splitContaining(String pane) =>
      spaces.map((s) => s.splitContaining(pane)).nonNulls.firstOrNull;

  IList<Space> get liveSpaces =>
      spaces.where((s) => !s.archived && !s.isPrivate).toIList();

  State get persisted {
    final kept = spaces.where((s) => !s.isPrivate).toIList();
    final ids = kept.map((s) => s.id).toISet();
    final active = session.activeSpace;
    return copyWith(
      spaces: kept,
      session: Session(
        openSpaces: session.openSpaces.where(ids.contains).toIList(),
        activeSpace: active != null && ids.contains(active) ? active : null,
      ),
    );
  }

  State updatingSpace(String id, Space Function(Space) transform) => copyWith(
    spaces: spaces.map((s) => s.id == id ? transform(s) : s).toIList(),
  );

  State updatingTab(String id, Tab Function(Tab) transform) => copyWith(
    favorites: favorites.map((t) => t.id == id ? transform(t) : t).toIList(),
    spaces: spaces.map((s) => s.updatingTab(id, transform)).toIList(),
  );

  State removingTab(String id) => copyWith(
    favorites: favorites.removeWhere((t) => t.id == id),
    spaces: spaces.map((s) => s.removingTab(id)).toIList(),
  );

  State updatingSplitEverywhere(String id, Split Function(Split) transform) =>
      copyWith(
        spaces: spaces.map((s) => s.updatingSplit(id, transform)).toIList(),
      );

  State withFavorites(IList<Tab> favorites) => copyWith(favorites: favorites);

  State withArchive(IList<ArchivedTab> archive) => copyWith(archive: archive);

  State withHistory(IList<HistoryEntry> history) => copyWith(history: history);

  State withSession(Session session) => copyWith(session: session);

  State withSettings(Settings settings) => copyWith(settings: settings);

  State withShortcuts(IMap<String, KeyCombo> shortcuts) =>
      copyWith(shortcuts: shortcuts);

  State withRules(IList<Rule> rules) => copyWith(rules: rules);

  ISet<String> get tabIds => favorites
      .map((t) => t.id)
      .followedBy(spaces.expand((s) => s.tabs.map((t) => t.id)))
      .toISet();

  ISet<String> get shownTabs =>
      spaces.where((s) => session.openSpaces.contains(s.id)).expand((space) {
        final selected = space.selected;
        if (selected == null) {
          return const <String>[];
        }
        return space.split(selected)?.panes.map((p) => p.id) ?? [selected];
      }).toISet();

  IList<String> tabsOn(String host) => favorites
      .followedBy(spaces.expand((s) => s.tabs))
      .where((t) => t.host == host)
      .map((t) => t.id)
      .toIList();

  State changed(State Function(State) change) {
    final next = change(this);
    return next.copyWith(
      loaded: next.loaded
          .where(next.tabIds.contains)
          .toISet()
          .addAll(next.shownTabs),
    );
  }

  State unloading(Iterable<String> ids) =>
      copyWith(loaded: loaded.removeAll(ids));

  State loading(String id) => copyWith(loaded: loaded.add(id));

  State stamping(Iterable<String> ids, DateTime now) => ids.fold(
    this,
    (state, id) => state.updatingTab(id, (tab) => tab.activeAt(now)),
  );
}

extension Ordered on ISet<String> {
  IList<String> get ordered => toIList().sort();
}
