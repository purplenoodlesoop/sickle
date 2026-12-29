import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/search/search_index.dart";

final class CommandCatalog {
  const CommandCatalog({this.phone = false});

  final bool phone;

  static const desktopOnly = {
    "commandBar",
    "toggleSidebar",
    "hardReload",
    "boosts",
    "translate",
    "showOriginal",
    "zoomIn",
    "zoomOut",
    "zoomReset",
    "findNext",
    "findPrevious",
    "findSelection",
    "printPage",
    "openLittle",
    "openFile",
  };

  static final _numbered = RegExp(r"^(space|favorite)\d$");

  static final IMap<String, String> phoneOnly = IMap(const {
    "newPrivateSpace": "New private Space",
    "desktopSite": "Toggle desktop site",
    "blockerSite": "Ad blocking for this site",
  });

  Iterable<MapEntry<String, String>> get _entries => phone
      ? titles.entries
            .where(
              (e) => !desktopOnly.contains(e.key) && !_numbered.hasMatch(e.key),
            )
            .followedBy(phoneOnly.entries)
      : titles.entries;

  static final IMap<String, String> titles = IMap({
    "commandBar": "Open the Command Bar",
    "newTab": "New tab",
    "closeTab": "Close tab",
    "reopenClosed": "Reopen closed tab",
    "nextTab": "Next tab",
    "previousTab": "Previous tab",
    "reload": "Reload",
    "hardReload": "Reload without cache",
    "back": "Back",
    "forward": "Forward",
    "toggleSidebar": "Toggle sidebar",
    "pinTab": "Pin or unpin tab",
    "favoriteTab": "Add to or remove from Favorites",
    "renameTab": "Rename tab",
    "copyLink": "Copy link",
    "copyLinkMarkdown": "Copy link as Markdown",
    "resetHome": "Return pinned tab home",
    "nextSpace": "Next Space",
    "previousSpace": "Previous Space",
    for (var n = 1; n <= 9; n++) "space$n": "Switch to Space $n",
    "newSpace": "New Space",
    "toggleArchive": "Show archived tabs",
    "settings": "Settings",
    "boosts": "Boosts for this site",
    "translate": "Translate page",
    "showOriginal": "Show original page",
    "newFolder": "New folder",
    "archiveTab": "Archive tab",
    "zoomIn": "Zoom in",
    "zoomOut": "Zoom out",
    "zoomReset": "Actual size",
    "findInPage": "Find in page",
    "findNext": "Find next match",
    "findPrevious": "Find previous match",
    "findSelection": "Find the selected text",
    "printPage": "Print page",
    "duplicateTab": "Duplicate tab",
    "openLittle": "New Little window",
    "clearSiteData": "Clear cookies and data for this site",
    "clearAllData": "Clear all cookies and website data",
    "openFile": "Open file",
    "makeDefaultBrowser": "Make Sickle the default browser",
    for (var n = 1; n <= 9; n++) "favorite$n": "Favorite $n",
  });

  String title(String action) => titles[action] ?? phoneOnly[action] ?? action;

  Iterable<SearchHit> matching(String query) => _entries
      .where((entry) => entry.value.toLowerCase().contains(query.toLowerCase()))
      .map(
        (entry) => SearchHit(
          id: "action:${entry.key}",
          kind: HitKind.action,
          title: entry.value,
          subtitle: "Action",
        ),
      );
}
