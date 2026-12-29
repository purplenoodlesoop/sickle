import "package:shell/app/device.dart";
import "package:shell/bridge/sidebar.g.dart";

sealed class MenuEntry {
  const MenuEntry();
}

class MenuItemEntry extends MenuEntry {
  const MenuItemEntry(
    this.label,
    this.run, {
    this.checked = false,
    this.danger = false,
    this.action,
    this.waits = false,
  });

  final String label;
  final Future<bool> Function() run;
  final bool checked;
  final bool danger;
  final String? action;

  /// Whether the menu stays up while the entry runs, for an entry that asks
  /// something first; every other entry closes the menu on the click and acts
  /// after.
  final bool waits;
}

class MenuDividerEntry extends MenuEntry {
  const MenuDividerEntry();
}

MenuItemEntry _item(
  String label,
  Future<void> Function() run, {
  String? action,
}) => MenuItemEntry(label, () async {
  await run();
  return false;
}, action: action);

MenuItemEntry _toggle(
  String label,
  bool checked,
  Future<void> Function() run,
) => MenuItemEntry(label, () async {
  await run();
  return false;
}, checked: checked);

extension TiersLookup on TiersView {
  (TabView, TierKind)? locate(String id) {
    for (final tab in favorites) {
      if (tab.id == id) {
        return (tab, TierKind.favorites);
      }
    }
    for (final item in pinned) {
      for (final tab in [?item.tab, ...?item.splitPanes]) {
        if (tab.id == id) {
          return (tab, TierKind.pinned);
        }
      }
    }
    for (final item in today) {
      for (final tab in [?item.tab, ...?item.splitPanes]) {
        if (tab.id == id) {
          return (tab, TierKind.today);
        }
      }
    }
    return null;
  }

  ItemView? item(String id) {
    for (final item in [...pinned, ...today]) {
      if (item.splitId == id || item.folderId == id) {
        return item;
      }
    }
    return null;
  }
}

List<MenuEntry> tabEntries(
  SidebarHost api, {
  required TabView tab,
  required TierKind tier,
  required TabView? selected,
  required bool isPrivate,
  required List<SpaceSummary> otherSpaces,
  required Future<String?> Function() askEmoji,
}) => [
  _item("Rename", () => api.beginRename(tab.id), action: "renameTab"),
  MenuItemEntry("Set icon…", () async {
    final emoji = await askEmoji();
    if (emoji != null) {
      await api.setEmoji(tab.id, emoji.trim().isEmpty ? null : emoji.trim());
    }
    return false;
  }, waits: true),
  _item("Duplicate", () => api.duplicateTab(tab.id), action: "duplicateTab"),
  const MenuDividerEntry(),
  if (!Device.phone &&
      selected != null &&
      selected.id != tab.id &&
      tier != TierKind.favorites)
    _item(
      "Split with ${selected.title}",
      () => api.splitTabs(selected.id, tab.id),
    ),
  if (tier == TierKind.today)
    _item("Pin", () => api.pinTab(tab.id), action: "pinTab"),
  if (tier == TierKind.pinned) ...[
    _item("Unpin", () => api.unpinTab(tab.id), action: "pinTab"),
    _item("Set as home", () => api.setHome(tab.id)),
    if (tab.awayFromHome)
      _item("Return home", () => api.resetHome(tab.id), action: "resetHome"),
  ],
  if (tier != TierKind.favorites && !isPrivate)
    _item(
      "Add to Favorites",
      () => api.favoriteTab(tab.id),
      action: "favoriteTab",
    ),
  if (tier == TierKind.favorites)
    _item(
      "Remove from Favorites",
      () => api.unfavoriteTab(tab.id),
      action: "favoriteTab",
    ),
  for (final space in otherSpaces)
    _item("Move to ${space.name}", () => api.moveTabToSpace(tab.id, space.id)),
  if (!Device.phone) ...[
    const MenuDividerEntry(),
    if (tab.translated)
      _item(
        "Show original",
        () => api.showOriginal(tab.id),
        action: "showOriginal",
      )
    else
      _item(
        "Translate page",
        () => api.translatePage(tab.id),
        action: "translate",
      ),
    const MenuDividerEntry(),
    _toggle(
      "Allow autoplay on this site",
      tab.autoplayAllowed,
      () => api.setAutoplay(tab.id, !tab.autoplayAllowed),
    ),
    _toggle(
      "Block ads on this site",
      tab.blocking,
      () => api.setBlocking(tab.id, !tab.blocking),
    ),
    _toggle(
      "Picture-in-picture on this site",
      tab.pictureInPicture,
      () => api.setPictureInPicture(tab.id, !tab.pictureInPicture),
    ),
  ],
  const MenuDividerEntry(),
  _item("Copy link", () => api.copyTabs([tab.id], "url"), action: "copyLink"),
  _item(
    "Copy link as Markdown",
    () => api.copyTabs([tab.id], "markdown"),
    action: "copyLinkMarkdown",
  ),
  _item("Copy title and link", () => api.copyTabs([tab.id], "titleAndUrl")),
  const MenuDividerEntry(),
  _item(
    tier == TierKind.today ? "Archive" : "Unload",
    () => api.closeTab(tab.id),
    action: "closeTab",
  ),
];

List<MenuEntry> folderEntries(SidebarHost api, String id) => [
  _item("Rename", () => api.beginRename(id)),
  _item("New folder inside", () => api.createFolder("New folder", id, 0)),
  if (!Device.phone) _item("Open as Split View", () => api.folderToSplit(id)),
  const MenuDividerEntry(),
  _item("Copy as Markdown list", () => api.copyFolder(id, "markdown")),
  _item("Copy links", () => api.copyFolder(id, "url")),
  if (!Device.phone)
    _item("Copy as HTML list", () => api.copyFolder(id, "html")),
  const MenuDividerEntry(),
  MenuItemEntry("Delete folder", () async {
    await api.deleteFolder(id);
    return false;
  }, danger: true),
];

List<MenuEntry> splitEntries(
  SidebarHost api, {
  required String id,
  required bool grid,
  required bool today,
}) => [
  _item(
    grid ? "Side by side" : "Grid",
    () => api.setSplitLayout(id, grid ? "row" : "grid"),
  ),
  if (today) _item("Pin", () => api.pinTab(id)),
  _item("Convert to folder", () => api.splitToFolder(id)),
  const MenuDividerEntry(),
  _item(today ? "Archive all" : "Close split", () => api.closeTab(id)),
];
