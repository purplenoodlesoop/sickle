import "package:shell/bridge/sidebar.g.dart";
import "package:sickle_core/sickle_core.dart" as core;

typedef SidebarSlices = ({
  SpaceView space,
  TiersView tiers,
  List<SpaceSummary> spaces,
  List<ArchivedView> archive,
  List<TabView> playing,
});

class SidebarViews {
  const SidebarViews(this.state, this.facts);

  final core.State state;
  final core.NativeFacts facts;

  SidebarSlices? of(String spaceId) {
    final space = state.space(spaceId);
    if (space == null) {
      return null;
    }
    final selected = space.selected;
    return (
      space: _space(space),
      tiers: TiersView(
        spaceId: space.id,
        favorites: space.isPrivate
            ? const []
            : [for (final t in state.favorites) tab(t, selected: selected)],
        pinned: _flatten(space.pinned, null, 0, selected),
        today: _flatten(space.today, null, 0, selected),
        selected: selected == null
            ? null
            : state.tab(selected).let((t) => tab(t, selected: selected)),
      ),
      spaces: [
        for (final s in state.spaces)
          if (!s.isPrivate)
            SpaceSummary(
              id: s.id,
              name: s.name,
              icon: s.icon,
              open: state.session.openSpaces.contains(s.id),
              archived: s.archived,
            ),
      ],
      archive: [
        for (final entry
            in state.archive.where((e) => e.space == space.id).toList()
              ..sort((a, b) => b.archivedAt.compareTo(a.archivedAt)))
          ArchivedView(
            id: entry.tab.id,
            url: entry.tab.url,
            title: entry.tab.displayTitle,
            faviconUrl: _icon(entry.tab),
            archivedAtMillis: entry.archivedAt.millisecondsSinceEpoch,
          ),
      ],
      playing: [
        for (final id in facts.playing)
          if (state.tab(id) case final t?) tab(t, selected: selected),
      ],
    );
  }

  SpaceView _space(core.Space space) {
    final theme = space.theme;
    final dark = core.ThemeColors.dark(theme, systemDark: facts.systemDark);
    final settings = state.settings;
    return SpaceView(
      spaceId: space.id,
      spaceName: space.name,
      spaceIcon: space.icon,
      archiveAfter: space.archiveAfter.name,
      peek: space.peek.name,
      themeBase: theme?.base ?? core.SpaceTheme.standard.base,
      themeCustom: theme != null,
      themeGradient: theme?.gradient ?? false,
      themeIntensity: theme?.intensity ?? 0.5,
      themeTint: theme?.tint ?? 0.5,
      themeVibrance: theme?.vibrance ?? 0.5,
      themeContrast: theme?.contrast ?? false,
      themeGrain: theme?.grain ?? 0,
      themeAppearance: theme?.appearance.name ?? "dark",
      themeBackground: core.ThemeColors.background(theme, dark: dark).hex,
      themeBackgroundEnd: core.ThemeColors.backgroundEnd(theme, dark: dark).hex,
      isPrivate: space.isPrivate,
      externalLinks: settings.externalLinks.name,
      rulesWithinSpace: settings.rulesWithinSpace,
      blockingPaused: settings.blockingPaused,
      blockingProblem: facts.blockingProblem,
      folders: _folders(space.pinned, ""),
      sidebarWidth: space.sidebarWidth ?? settings.sidebarWidth,
    );
  }

  String? _icon(core.Tab tab) {
    final url = tab.iconUrl;
    return url == null ? null : facts.icons[url];
  }

  TabView tab(core.Tab tab, {required String? selected}) {
    final page = facts.pages[tab.id];
    final host = tab.host ?? "";
    final settings = state.settings;
    return TabView(
      id: tab.id,
      url: tab.url,
      title: tab.displayTitle,
      emoji: tab.emoji,
      faviconUrl: _icon(tab),
      live: page != null,
      loading: page?.loading ?? false,
      selected: tab.id == selected,
      hasHome: tab.home != null,
      awayFromHome: tab.awayFromHome,
      localhost: tab.isLocalhost,
      audible: page?.audible ?? false,
      mediaTitle: page?.mediaTitle,
      muted: page?.muted ?? false,
      hasVideo: page?.hasVideo ?? false,
      autoplayAllowed: settings.autoplayAllowed.contains(host),
      pictureInPicture: !settings.pictureInPictureOff.contains(host),
      blocking: settings.blocks(tab.host),
      canGoBack: page?.canGoBack ?? false,
      canGoForward: page?.canGoForward ?? false,
      translated: page?.translated ?? false,
      activatedAtMillis: tab.activatedAt.millisecondsSinceEpoch,
    );
  }

  List<ItemView> _flatten(
    Iterable<core.Item> items,
    String? parent,
    int depth,
    String? selected,
  ) => [
    for (final (index, item) in items.indexed)
      ...switch (item) {
        core.TabItem(tab: final t) => [
          ItemView(
            tab: tab(t, selected: selected),
            parentFolderId: parent,
            depth: depth,
            index: index,
          ),
        ],
        core.FolderItem(:final folder) => [
          ItemView(
            folderId: folder.id,
            folderName: folder.name,
            folderCollapsed: folder.collapsed,
            parentFolderId: parent,
            depth: depth,
            index: index,
          ),
          ..._flatten(
            folder.items,
            folder.id,
            depth + 1,
            selected,
          ).where((row) => !folder.collapsed || (row.tab?.live ?? false)),
        ],
        core.SplitItem(:final split) => [
          ItemView(
            splitId: split.id,
            splitLayout: split.layout.name,
            splitFocused: split.focused,
            splitPanes: [
              for (final pane in split.panes)
                tab(pane, selected: split.focused),
            ],
            splitSelected: split.id == selected,
            parentFolderId: parent,
            depth: depth,
            index: index,
          ),
        ],
      },
  ];

  List<FolderOption> _folders(Iterable<core.Item> items, String prefix) => [
    for (final item in items)
      if (item case core.FolderItem(:final folder)) ...[
        FolderOption(
          id: folder.id,
          name: prefix.isEmpty ? folder.name : "$prefix / ${folder.name}",
        ),
        ..._folders(
          folder.items,
          prefix.isEmpty ? folder.name : "$prefix / ${folder.name}",
        ),
      ],
  ];
}
