import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";

typedef Json = Map<String, Object?>;

class CoreEvent {
  const CoreEvent(this.kind, this.payload);

  factory CoreEvent.of(Json json) =>
      CoreEvent(json["kind"]! as String, json["payload"] as Json? ?? const {});

  final String kind;
  final Json payload;

  static const _date = SwiftDate();

  String _s(String key) => payload[key]! as String;
  String? _o(String key) => payload[key] as String?;
  bool _b(String key) => payload[key]! as bool;
  int _i(String key) => (payload[key]! as num).toInt();
  double _d(String key) => (payload[key]! as num).toDouble();
  DateTime _at([String key = "at"]) => _date.fromJson(_s(key));
  Json _j(String key) => payload[key]! as Json;
  ISet<String> _set(String key) =>
      (payload[key] as List<Object?>? ?? const []).cast<String>().toISet();

  Placement _placement(String key) {
    final json = _j(key);
    final folder = json["folder"] as String?;
    return Placement(
      folder == null ? const Slot.root() : Slot.folder(folder),
      (json["index"]! as num).toInt(),
    );
  }

  Firing fire(Scope scope) => switch (kind) {
    "tabOpened" => scope.fire(tabOpened, (
      tab: Tab.fromJson(_j("tab")),
      space: _s("space"),
      select: _b("select"),
    )),
    "tabSelected" => scope.fire(tabSelected, (id: _s("id"), at: _at())),
    "tabClosed" => scope.fire(tabClosed, (
      id: _s("id"),
      at: _at(),
      live: _set("live"),
    )),
    "tabRemoved" => scope.fire(tabRemoved, _s("id")),
    "pinToggled" => scope.fire(pinToggled, _s("id")),
    "favoriteToggled" => scope.fire(favoriteToggled, (
      id: _s("id"),
      into: _s("into"),
    )),
    "tabNavigated" => scope.fire(tabNavigated, (
      id: _s("id"),
      url: _s("url"),
      title: _s("title"),
    )),
    "tabTitled" => scope.fire(tabTitled, (id: _s("id"), title: _s("title"))),
    "tabScrolled" => scope.fire(tabScrolled, (id: _s("id"), y: _d("y"))),
    "tabRenamed" => scope.fire(tabRenamed, (id: _s("id"), name: _o("name"))),
    "emojiSet" => scope.fire(emojiSet, (id: _s("id"), emoji: _o("emoji"))),
    "iconFound" => scope.fire(iconFound, (id: _s("id"), url: _o("url"))),
    "tabPinned" => scope.fire(tabPinned, _s("id")),
    "tabUnpinned" => scope.fire(tabUnpinned, _s("id")),
    "tabFavorited" => scope.fire(tabFavorited, _s("id")),
    "favoriteReordered" => scope.fire(favoriteReordered, (
      id: _s("id"),
      to: _i("to"),
    )),
    "tabUnfavorited" => scope.fire(tabUnfavorited, (
      id: _s("id"),
      into: _s("into"),
    )),
    "homeReset" => scope.fire(homeReset, _s("id")),
    "homeSet" => scope.fire(homeSet, _s("id")),
    "tabMoved" => scope.fire(tabMoved, (
      id: _s("id"),
      space: _s("space"),
      to: _placement("to"),
    )),
    "tabMovedToToday" => scope.fire(tabMovedToToday, (
      id: _s("id"),
      space: _s("space"),
      index: _i("index"),
    )),
    "tabMovedToSpace" => scope.fire(tabMovedToSpace, (
      id: _s("id"),
      space: _s("space"),
    )),
    _ => _folderSplitOrArchive(scope),
  };

  Firing _folderSplitOrArchive(Scope scope) => switch (kind) {
    "folderCreated" => scope.fire(folderCreated, (
      folder: Folder.fromJson(_j("folder")),
      space: _s("space"),
      at: _placement("at"),
    )),
    "folderRenamed" => scope.fire(folderRenamed, (
      id: _s("id"),
      name: _s("name"),
    )),
    "folderToggled" => scope.fire(folderToggled, _s("id")),
    "folderDeleted" => scope.fire(folderDeleted, (id: _s("id"), at: _at())),
    "folderMoved" => scope.fire(folderMoved, (
      id: _s("id"),
      space: _s("space"),
      to: _placement("to"),
    )),
    "splitCreated" => scope.fire(splitCreated, (
      first: _s("first"),
      second: _s("second"),
      id: _s("id"),
    )),
    "addedToSplit" => scope.fire(addedToSplit, (
      tab: _s("tab"),
      split: _s("split"),
    )),
    "panePopped" => scope.fire(panePopped, _s("pane")),
    "paneFocused" => scope.fire(paneFocused, (pane: _s("pane"), at: _at())),
    "splitLaidOut" => scope.fire(splitLaidOut, (
      split: _s("split"),
      layout: SplitLayout.values.byName(_s("layout")),
    )),
    "splitResized" => scope.fire(splitResized, (
      split: _s("split"),
      fractions: (payload["fractions"]! as List<Object?>)
          .map((f) => (f! as num).toDouble())
          .toIList(),
    )),
    "folderSplit" => scope.fire(folderSplit, _s("folder")),
    "splitFolded" => scope.fire(splitFolded, _s("split")),
    "tabArchived" => scope.fire(tabArchived, (id: _s("id"), at: _at())),
    "tabRestored" => scope.fire(tabRestored, (id: _s("id"), at: _at())),
    "archivedRemoved" => scope.fire(archivedRemoved, _s("id")),
    "minuteTicked" => scope.fire(minuteTicked, (
      at: _at(),
      live: _set("live"),
      playing: _set("playing"),
      holding: _set("holding"),
      constrained: _b("constrained"),
      strain: (
        shortage: Shortage.values.byName(_s("shortage")),
        heavy: _set("heavy"),
        huge: _set("huge"),
        away: _b("away"),
      ),
    )),
    _ => _spaceOrSetting(scope),
  };

  Firing _spaceOrSetting(Scope scope) => switch (kind) {
    "spaceCreated" => scope.fire(spaceCreated, Space.fromJson(_j("space"))),
    "spaceRenamed" => scope.fire(spaceRenamed, (
      id: _s("id"),
      name: _s("name"),
    )),
    "spaceIconSet" => scope.fire(spaceIconSet, (
      id: _s("id"),
      icon: _s("icon"),
    )),
    "spacesReordered" => scope.fire(
      spacesReordered,
      (payload["order"]! as List<Object?>).cast<String>().toIList(),
    ),
    "spaceArchived" => scope.fire(spaceArchived, _s("id")),
    "spaceRestored" => scope.fire(spaceRestored, _s("id")),
    "archiveIntervalSet" => scope.fire(archiveIntervalSet, (
      id: _s("id"),
      interval: ArchiveInterval.values.byName(_s("interval")),
    )),
    "sidebarWidthSet" => scope.fire(sidebarWidthSet, (
      id: _s("id"),
      width: (payload["width"] as num?)?.toDouble(),
    )),
    "peekSet" => scope.fire(peekSet, (
      id: _s("id"),
      scope: PeekScope.values.byName(_s("scope")),
    )),
    "themeSet" => scope.fire(themeSet, (
      id: _s("id"),
      theme: payload["theme"] == null ? null : SpaceTheme.fromJson(_j("theme")),
    )),
    "spaceShown" => scope.fire(spaceShown, _s("id")),
    "spaceHidden" => scope.fire(spaceHidden, _s("id")),
    "spaceActivated" => scope.fire(spaceActivated, _s("id")),
    "spaceReplaced" => scope.fire(spaceReplaced, (id: _s("id"), by: _s("by"))),
    "spaceRemoved" => scope.fire(spaceRemoved, _s("id")),
    "pageVisited" => scope.fire(pageVisited, (
      url: _s("url"),
      title: _s("title"),
      at: _at(),
    )),
    "historyCleared" => scope.fire(historyCleared, null),
    _ => _setting(scope),
  };

  Firing _setting(Scope scope) => switch (kind) {
    "settingsReplaced" => scope.fire(
      settingsReplaced,
      Settings.fromJson(_j("settings")),
    ),
    "shortcutBound" => scope.fire(shortcutBound, (
      action: _s("action"),
      combo: payload["combo"] == null ? null : KeyCombo.fromJson(_j("combo")),
    )),
    "externalLinksSet" => scope.fire(
      externalLinksSet,
      ExternalLinkTarget.values.byName(_s("target")),
    ),
    "rulesWithinSpaceSet" => scope.fire(rulesWithinSpaceSet, _b("enabled")),
    "autoplaySet" => scope.fire(autoplaySet, (
      host: _s("host"),
      allowed: _b("allowed"),
    )),
    "pictureInPictureSet" => scope.fire(pictureInPictureSet, (
      host: _s("host"),
      enabled: _b("enabled"),
    )),
    "blockingPausedSet" => scope.fire(blockingPausedSet, _b("paused")),
    "blockingSet" => scope.fire(blockingSet, (
      host: _s("host"),
      enabled: _b("enabled"),
    )),
    "captureAnswered" => scope.fire(captureAnswered, (
      host: _s("host"),
      kind: CaptureKind.values.byName(_s("kind")),
      granted: _b("granted"),
    )),
    "captureForgotten" => scope.fire(captureForgotten, (
      host: _s("host"),
      kind: CaptureKind.values.byName(_s("kind")),
    )),
    "appLinkAllowed" => scope.fire(appLinkAllowed, (
      host: _s("host"),
      scheme: _s("scheme"),
    )),
    "zoomSet" => scope.fire(zoomSet, (host: _s("host"), level: _d("level"))),
    "ruleSaved" => scope.fire(ruleSaved, Rule.fromJson(_j("rule"))),
    "ruleDeleted" => scope.fire(ruleDeleted, _s("id")),
    "ruleMoved" => scope.fire(ruleMoved, (id: _s("id"), to: _i("to"))),
    _ => throw FormatException("unknown core event $kind"),
  };
}
