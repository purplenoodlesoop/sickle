import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/app/palette_seed.dart";
import "package:shell/bridge/sidebar.g.dart";

final spaceRendered = Event<SpaceView>();
final tiersRendered = Event<TiersView>();
final spacesRendered = Event<List<SpaceSummary>>();
final archiveRendered = Event<List<ArchivedView>>();
final downloadsRendered = Event<List<DownloadView>>();
final playingRendered = Event<List<TabView>>();
final extensionsRendered = Event<List<ExtensionView>>();
final selectPressed = Event<String>();
final closePressed = Event<String>();

final spaceView = Store<SpaceView?>.accum((ctx) {
  ctx.on(spaceRendered).set((rendered) => rendered);
  return null;
});

final tiers = Store<TiersView?>.accum((ctx) {
  ctx.on(tiersRendered).set((rendered) => rendered);
  return null;
});

final spaces = Store<IList<SpaceSummary>>.accum((ctx) {
  ctx.on(spacesRendered).set((rendered) => rendered.toIList());
  return const IListConst([]);
});

final archive = Store<IList<ArchivedView>>.accum((ctx) {
  ctx.on(archiveRendered).set((rendered) => rendered.toIList());
  return const IListConst([]);
});

final downloads = Store<IList<DownloadView>>.accum((ctx) {
  ctx.on(downloadsRendered).set((rendered) => rendered.toIList());
  return const IListConst([]);
});

final playingTabs = Store<IList<TabView>>.accum((ctx) {
  ctx.on(playingRendered).set((rendered) => rendered.toIList());
  return const IListConst([]);
});

final extensions = Store<IList<ExtensionView>>.accum((ctx) {
  ctx.on(extensionsRendered).set((rendered) => rendered.toIList());
  return const IListConst([]);
});

final pendingSelection = Store<String?>.accum((ctx) {
  ctx.on(selectPressed).set((id) => id);
  ctx.on(tiersRendered).parallel((rendered) async* {
    final pending = ctx.current;
    if (pending != null &&
        (rendered.selectedId == pending ||
            !rendered.itemIds.contains(pending))) {
      yield (_) => null;
    }
  });
  return null;
});

final closing = Store<ISet<String>>.accum((ctx) {
  ctx.on(closePressed).set((id) => ctx.current.add(id));
  ctx.on(tiersRendered).parallel((rendered) async* {
    final present = rendered.itemIds;
    yield (now) => now.where(present.contains).toISet();
  });
  return const ISetConst({});
});

final selectedId = Store<String?>.derive(
  (s) => pendingSelection(s) ?? tiers(s)?.selectedId,
);

final favorites = Store<IList<TabView>>.derive((s) {
  final gone = closing(s);
  return (tiers(s)?.favorites ?? const <TabView>[])
      .where((t) => !gone.contains(t.id))
      .toIList();
});

final pinned = Store<IList<ItemView>>.derive(
  (s) => (tiers(s)?.pinned ?? const <ItemView>[]).without(closing(s)),
);

final today = Store<IList<ItemView>>.derive(
  (s) => (tiers(s)?.today ?? const <ItemView>[]).without(closing(s)),
);

extension on List<ItemView> {
  IList<ItemView> without(ISet<String> gone) => where((i) {
    final id = i.tab?.id ?? i.splitId;
    return id == null || !gone.contains(id);
  }).toIList();
}

extension TiersViewTabs on TiersView {
  List<TabView> get tabs => [
    ...this.favorites,
    ...this.pinned.expand((i) => [?i.tab, ...?i.splitPanes]),
    ...this.today.expand((i) => [?i.tab, ...?i.splitPanes]),
  ];

  Set<String> get tabIds => tabs.map((t) => t.id).toSet();

  Map<String, TierKind> get tierOf => {
    for (final tab in this.favorites) tab.id: TierKind.favorites,
    for (final item in this.pinned)
      for (final tab in [?item.tab, ...?item.splitPanes])
        tab.id: TierKind.pinned,
    for (final item in this.today)
      for (final tab in [?item.tab, ...?item.splitPanes])
        tab.id: TierKind.today,
  };

  Set<String> get itemIds => {
    ...tabIds,
    for (final item in [...this.pinned, ...this.today]) ?item.splitId,
  };

  String? get selectedId {
    for (final item in [...this.pinned, ...this.today]) {
      if (item.splitSelected ?? false) {
        return item.splitId;
      }
    }
    for (final tab in tabs) {
      if (tab.selected) {
        return tab.id;
      }
    }
    return null;
  }
}

final allTabs = Store<IList<TabView>>.derive(
  (s) => (tiers(s)?.tabs ?? const <TabView>[]).toIList(),
);

final selectedTab = Store<TabView?>.derive((s) {
  final current = tiers(s);
  if (current?.selected case final TabView tab) {
    return tab;
  }
  for (final tab in current?.tabs ?? const <TabView>[]) {
    if (tab.selected) {
      return tab;
    }
  }
  return null;
});

final selectedUrl = selectedTab.select((t) => t?.url);

final isPrivate = spaceView.select((v) => v?.isPrivate ?? false);

final paletteSeed = Store<PaletteSeed?>.derive((s) {
  final v = spaceView(s);
  if (v == null) {
    return null;
  }
  return PaletteSeed(
    base: v.themeBase,
    background: v.themeBackground,
    backgroundEnd: v.themeBackgroundEnd,
    dark: v.themeAppearance != "light",
    contrast: v.themeContrast,
  );
});
