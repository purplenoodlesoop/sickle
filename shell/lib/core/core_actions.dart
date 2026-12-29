import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:sickle_core/sickle_core.dart" as core;

class CoreActions extends SidebarHost {
  CoreActions(this.scope, this.shownSpace);

  final Scope scope;
  final String? Function() shownSpace;

  core.State get state => scope.read(core.world);

  String get space =>
      shownSpace() ?? state.session.activeSpace ?? state.spaces.first.id;

  static DateTime get now => DateTime.now();

  static core.Placement placement(String? folder, int index) => core.Placement(
    folder == null ? const core.Slot.root() : core.Slot.folder(folder),
    index,
  );

  String? hostOf(String tab) => state.tab(tab)?.host;

  @override
  Future<void> selectTab(String id) async {
    final owner = state.spaceContaining(id)?.id;
    if (owner != null && owner != space) {
      await switchSpace(owner);
    }
    await scope.fire(core.tabSelected, (id: id, at: now)).settled;
  }

  String? get selected => state.space(space)?.selected;

  Future<void> openPage(String url, {bool select = true}) =>
      openTab(url, select: select);

  Future<void> openTab(String url, {bool select = true}) =>
      scope.fire(core.tabOpened, (
        tab: core.Tab.opened(id: core.Ids.fresh(), url: url, at: now),
        space: space,
        select: select,
      )).settled;

  Future<String?> openRouted(
    String url, {
    String? sourceApp,
    bool follow = false,
  }) async {
    final routed = state.route(
      url,
      sourceApp: sourceApp,
      from: space,
      allowLittle: false,
    );
    if (routed == null) {
      return null;
    }
    if (follow && routed.space != space) {
      await switchSpace(routed.space);
    }
    final id = core.Ids.fresh();
    await scope.fire(core.tabOpened, (
      tab: core.Tab.opened(id: id, url: url, at: now),
      space: routed.space,
      select: follow || routed.space == space,
    )).settled;
    await switch (routed.tier) {
      core.Tier.pinned => scope.fire(core.tabMoved, (
        id: id,
        space: routed.space,
        to: placement(routed.folder, 1 << 30),
      )).settled,
      core.Tier.favorites => scope.fire(core.tabFavorited, id).settled,
      core.Tier.today => Future<void>.value(),
    };
    return id;
  }

  @override
  Future<void> openUrl(String url, bool select) =>
      openPage(core.Address(url).resolved, select: select);

  @override
  Future<void> run(String resultId, String query) async {
    final split = resultId.indexOf(":");
    if (split < 0) {
      return;
    }
    final value = resultId.substring(split + 1);
    await switch (resultId.substring(0, split)) {
      "url" => openPage(value),
      "search" => openPage(core.Address(value).search),
      "tab" => selectTab(value),
      "space" => switchSpace(value),
      "archived" => restoreArchived(value),
      "action" => perform(value),
      _ => Future<void>.value(),
    };
  }

  Future<void> perform(String action) async {
    final tab = selected;
    await switch (action) {
      "closeTab" when tab != null => closeTab(tab),
      "archiveTab" when tab != null => scope.fire(core.tabArchived, (
        id: tab,
        at: now,
      )).settled,
      "pinTab" when tab != null => scope.fire(core.pinToggled, tab).settled,
      "favoriteTab" when tab != null =>
        state.favorites.any((t) => t.id == tab)
            ? unfavoriteTab(tab)
            : favoriteTab(tab),
      "duplicateTab" when tab != null => duplicateTab(tab),
      "renameTab" when tab != null => beginRename(tab),
      "resetHome" when tab != null => resetHome(tab),
      "reopenClosed" => _reopenClosed(),
      "newSpace" => createSpace("New Space"),
      "newFolder" => createFolder("New folder", null, 0),
      "reload" => reload(),
      "back" => goBack(),
      "forward" => goForward(),
      _ => performElsewhere(action),
    };
  }

  Future<void> performElsewhere(String action) async {}

  Future<void> _reopenClosed() async {
    final last = state.archive.where((a) => a.space == space).lastOrNull;
    if (last != null) {
      await restoreArchived(last.tab.id);
    }
  }

  @override
  Future<void> closeTab(String id) =>
      scope.fire(core.tabClosed, (id: id, at: now, live: state.loaded)).settled;

  @override
  Future<void> pinTab(String id) => scope.fire(core.tabPinned, id).settled;

  @override
  Future<void> unpinTab(String id) => scope.fire(core.tabUnpinned, id).settled;

  @override
  Future<void> favoriteTab(String id) =>
      scope.fire(core.tabFavorited, id).settled;

  @override
  Future<void> unfavoriteTab(String id) =>
      scope.fire(core.tabUnfavorited, (id: id, into: space)).settled;

  @override
  Future<void> renameTab(String id, String? name) =>
      scope.fire(core.tabRenamed, (id: id, name: name)).settled;

  @override
  Future<void> setEmoji(String id, String? emoji) =>
      scope.fire(core.emojiSet, (id: id, emoji: emoji)).settled;

  @override
  Future<void> resetHome(String id) => scope.fire(core.homeReset, id).settled;

  @override
  Future<void> setHome(String id) => scope.fire(core.homeSet, id).settled;

  @override
  Future<void> duplicateTab(String id) async {
    final tab = state.tab(id);
    if (tab == null) {
      return;
    }
    await scope.fire(core.tabOpened, (
      tab: core.Tab.opened(
        id: core.Ids.fresh(),
        url: tab.url,
        at: now,
        title: tab.title,
      ),
      space: space,
      select: true,
    )).settled;
  }

  @override
  Future<void> moveTab(String id, TierKind tier, String? folderId, int index) =>
      switch (tier) {
        TierKind.favorites =>
          scope
              .fire(core.tabFavorited, id)
              .settled
              .then(
                (_) => scope.fire(core.favoriteReordered, (
                  id: id,
                  to: index,
                )).settled,
              ),
        TierKind.today => scope.fire(core.tabMovedToToday, (
          id: id,
          space: space,
          index: index,
        )).settled,
        TierKind.pinned => scope.fire(core.tabMoved, (
          id: id,
          space: space,
          to: placement(folderId, index),
        )).settled,
      };

  @override
  Future<void> moveTabToSpace(String id, String spaceId) =>
      scope.fire(core.tabMovedToSpace, (id: id, space: spaceId)).settled;

  @override
  Future<void> createFolder(String name, String? parentFolderId, int index) =>
      scope.fire(core.folderCreated, (
        folder: core.Folder(id: core.Ids.fresh(), name: name),
        space: space,
        at: placement(parentFolderId, index),
      )).settled;

  @override
  Future<void> renameFolder(String id, String name) =>
      scope.fire(core.folderRenamed, (id: id, name: name)).settled;

  @override
  Future<void> toggleFolder(String id) =>
      scope.fire(core.folderToggled, id).settled;

  @override
  Future<void> deleteFolder(String id) =>
      scope.fire(core.folderDeleted, (id: id, at: now)).settled;

  @override
  Future<void> moveFolder(String id, String? parentFolderId, int index) =>
      scope.fire(core.folderMoved, (
        id: id,
        space: space,
        to: placement(parentFolderId, index),
      )).settled;

  @override
  Future<void> switchSpace(String id) =>
      scope.fire(core.spaceActivated, id).settled;

  @override
  Future<void> createSpace(String name) async {
    final created = core.Space(id: core.Ids.fresh(), name: name);
    await scope.fire(core.spaceCreated, created).settled;
    await switchSpace(created.id);
  }

  @override
  Future<void> renameSpace(String id, String name) =>
      scope.fire(core.spaceRenamed, (id: id, name: name)).settled;

  @override
  Future<void> setSpaceIcon(String id, String icon) =>
      scope.fire(core.spaceIconSet, (id: id, icon: icon)).settled;

  @override
  Future<void> reorderSpaces(List<String> ids) =>
      scope.fire(core.spacesReordered, ids.toIList()).settled;

  @override
  Future<void> archiveSpace(String id) =>
      scope.fire(core.spaceArchived, id).settled;

  @override
  Future<void> restoreSpace(String id) =>
      scope.fire(core.spaceRestored, id).settled;

  @override
  Future<void> setArchiveAfter(String interval) => scope.fire(
    core.archiveIntervalSet,
    (id: space, interval: core.ArchiveInterval.values.byName(interval)),
  ).settled;

  @override
  Future<void> setSidebarWidth(double width) =>
      scope.fire(core.sidebarWidthSet, (id: space, width: width)).settled;

  @override
  Future<void> setPeek(String scope) => this.scope.fire(core.peekSet, (
    id: space,
    scope: core.PeekScope.values.byName(scope),
  )).settled;

  @override
  Future<void> splitTabs(String id, String withId) => scope.fire(
    core.splitCreated,
    (first: id, second: withId, id: core.Ids.fresh()),
  ).settled;

  @override
  Future<void> addToSplit(String splitId, String tabId) =>
      scope.fire(core.addedToSplit, (tab: tabId, split: splitId)).settled;

  @override
  Future<void> popPane(String tabId) =>
      scope.fire(core.panePopped, tabId).settled;

  @override
  Future<void> focusPane(String tabId) =>
      scope.fire(core.paneFocused, (pane: tabId, at: now)).settled;

  @override
  Future<void> setSplitLayout(String splitId, String layout) => scope.fire(
    core.splitLaidOut,
    (split: splitId, layout: core.SplitLayout.values.byName(layout)),
  ).settled;

  @override
  Future<void> folderToSplit(String folderId) =>
      scope.fire(core.folderSplit, folderId).settled;

  @override
  Future<void> splitToFolder(String splitId) =>
      scope.fire(core.splitFolded, splitId).settled;

  @override
  Future<void> restoreArchived(String id) =>
      scope.fire(core.tabRestored, (id: id, at: now)).settled;

  @override
  Future<void> removeArchived(String id) =>
      scope.fire(core.archivedRemoved, id).settled;

  @override
  Future<List<RuleView>> rules() async => [
    for (final rule in state.rules)
      RuleView(
        id: rule.id,
        domain: rule.match.domain,
        pattern: rule.match.pattern,
        sourceApp: rule.match.sourceApp,
        spaceId: rule.target.space,
        tier: rule.target.tier.name,
        folderId: rule.target.folder,
        littleWindow: rule.target.littleWindow,
      ),
  ];

  @override
  Future<void> saveRule(RuleView rule) => scope
      .fire(
        core.ruleSaved,
        core.Rule(
          id: rule.id.isEmpty ? core.Ids.fresh() : rule.id,
          match: core.RuleMatch(
            domain: rule.domain,
            pattern: rule.pattern,
            sourceApp: rule.sourceApp,
          ),
          target: core.RuleTarget(
            space: rule.spaceId,
            folder: rule.folderId,
            tier: core.Tier.values.asNameMap()[rule.tier] ?? core.Tier.today,
            littleWindow: rule.littleWindow,
          ),
        ),
      )
      .settled;

  @override
  Future<void> deleteRule(String id) =>
      scope.fire(core.ruleDeleted, id).settled;

  @override
  Future<void> moveRule(String id, int index) =>
      scope.fire(core.ruleMoved, (id: id, to: index)).settled;

  @override
  Future<void> resetTheme() =>
      scope.fire(core.themeSet, (id: space, theme: null)).settled;

  @override
  Future<void> setTheme(ThemeEdit theme) => scope.fire(core.themeSet, (
    id: space,
    theme: core.SpaceTheme(
      base: theme.base,
      gradient: theme.gradient,
      intensity: theme.intensity,
      tint: theme.tint,
      vibrance: theme.vibrance,
      contrast: theme.contrast,
      grain: theme.grain,
      appearance:
          core.ThemeAppearance.values.asNameMap()[theme.appearance] ??
          core.ThemeAppearance.dark,
    ),
  )).settled;

  @override
  Future<void> setExternalLinks(String target) => scope
      .fire(
        core.externalLinksSet,
        core.ExternalLinkTarget.values.byName(target),
      )
      .settled;

  @override
  Future<void> setRulesWithinSpace(bool enabled) =>
      scope.fire(core.rulesWithinSpaceSet, enabled).settled;

  @override
  Future<void> setAutoplay(String tabId, bool allowed) async {
    final host = hostOf(tabId);
    if (host != null) {
      await scope.fire(core.autoplaySet, (
        host: host,
        allowed: allowed,
      )).settled;
    }
  }

  @override
  Future<void> setPictureInPicture(String tabId, bool enabled) async {
    final host = hostOf(tabId);
    if (host != null) {
      await scope.fire(core.pictureInPictureSet, (
        host: host,
        enabled: enabled,
      )).settled;
    }
  }

  @override
  Future<void> setBlocking(String tabId, bool enabled) async {
    final host = hostOf(tabId);
    if (host != null) {
      await scope.fire(core.blockingSet, (
        host: host,
        enabled: enabled,
      )).settled;
    }
  }

  @override
  Future<void> setBlockingPaused(bool paused) =>
      scope.fire(core.blockingPausedSet, paused).settled;

  @override
  Future<List<PermissionView>> sitePermissions() async => [
    for (final answer
        in [...state.settings.sites.capture]..sort(
          (a, b) => "${a.host} ${a.kind.title}".compareTo(
            "${b.host} ${b.kind.title}",
          ),
        ))
      PermissionView(
        host: answer.host,
        kind: answer.kind.name,
        title: answer.kind.title,
        granted: answer.granted,
      ),
  ];

  @override
  Future<void> setSitePermission(String host, String kind, bool granted) =>
      scope.fire(core.captureAnswered, (
        host: host,
        kind: core.CaptureKind.values.byName(kind),
        granted: granted,
      )).settled;

  @override
  Future<void> forgetSitePermission(String host, String kind) => scope.fire(
    core.captureForgotten,
    (host: host, kind: core.CaptureKind.values.byName(kind)),
  ).settled;
}
