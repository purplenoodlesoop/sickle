import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/core/core_actions.dart";
import "package:shell/mobile/bridge/page.g.dart";
import "package:shell/mobile/mobile_runtime.dart";
import "package:shell/mobile/store/find.dart";
import "package:shell/mobile/store/peek.dart";
import "package:shell/mobile/store/prompts.dart";
import "package:shell/mobile/store/sheet.dart";
import "package:shell/overlay/model/menu.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/store/rename.dart";
import "package:sickle_core/sickle_core.dart" as core;

class MobileHost extends CoreActions {
  MobileHost(this.runtime, this.ui)
    : super(runtime.scope, () => runtime.activeSpace);

  final MobileRuntime runtime;
  final Scope Function() ui;

  Future<void> _menu(MenuKind kind, String id) =>
      ui().fire(menuOpened, MenuRequest(kind, id, 0, 0)).settled;

  String? neighbour(int step) {
    final space = state.space(this.space);
    if (space == null) {
      return null;
    }
    final order = state.selectionOrder(space);
    final at = order.indexOf(runtime.shownTab ?? "");
    final next = at + step;
    return at < 0 || next < 0 || next >= order.length ? null : order[next];
  }

  Future<void> stepTab(int step) async {
    final space = state.space(this.space);
    final shown = runtime.shownTab;
    if (space == null) {
      return;
    }
    final order = state.selectionOrder(space);
    if (order.isEmpty) {
      return;
    }
    final at = shown == null ? -1 : order.indexOf(shown);
    final next = (at + step).clamp(0, order.length - 1);
    if (order[next] != shown) {
      await HapticFeedback.selectionClick();
      await selectTab(order[next]);
    }
  }

  @override
  Future<void> tabMenu(String id, double top) => _menu(MenuKind.tab, id);

  @override
  Future<void> folderMenu(String id, double top) => _menu(MenuKind.folder, id);

  @override
  Future<void> splitMenu(String id, double top) => _menu(MenuKind.split, id);

  @override
  Future<void> beginRename(String id) async {
    await ui().fire(sheetOpened, null).settled;
    await ui().fire(renameAsked, id).settled;
  }

  @override
  Future<List<ShortcutView>> shortcuts() async => const [];

  @override
  Future<void> mediaAction(String tabId, String action) =>
      pages.media(tabId, action);

  @override
  Future<void> copyFolder(String folderId, String format) async {
    final folder = state.spaces
        .map((s) => s.pinned.folder(folderId) ?? s.today.folder(folderId))
        .nonNulls
        .firstOrNull;
    if (folder != null) {
      await copyTabs([for (final tab in folder.items.allTabs) tab.id], format);
    }
  }

  @override
  Future<void> copyTabs(List<String> tabIds, String format) async {
    final tabs = [for (final id in tabIds) ?state.tab(id)];
    final text = tabs
        .map(
          (t) => switch (format) {
            "markdown" => "[${t.displayTitle}](${t.url})",
            "titleAndUrl" => "${t.displayTitle}\n${t.url}",
            _ => t.url,
          },
        )
        .join("\n");
    await Clipboard.setData(ClipboardData(text: text));
  }

  PageHost get pages => runtime.pages;

  Future<void> _blockerSite() async {
    await ui().fire(commandBarClosed, null).settled;
    await ui().fire(sheetClosed, null).settled;
    await ui().fire(peekOpened, Peeked.blocker).settled;
  }

  Future<void> _blockerSettings() async {
    final url = await pages.blockerSettings();
    if (url != null) {
      await ui().fire(sheetClosed, null).settled;
      await openTab(url);
    }
  }

  Future<void> _clear({required bool site}) async {
    final tab = runtime.shownTab;
    final host = tab == null ? null : hostOf(tab);
    if (site && host == null) {
      return;
    }
    final answer = await ui().ask(
      Prompt(
        tab: tab ?? "",
        host: site ? "Clear data for $host?" : "Clear all website data?",
        kind: PromptKind.confirm,
        choices: [],
        passwordOnly: false,
        value: "Clear",
        message: site
            ? "Cookies, storage and caches for $host and its subdomains "
                  "are removed, signing you out there. Its open tabs reload."
            : "Cookies, storage and caches for every site are removed, "
                  "signing you out everywhere. History, tabs and site "
                  "permissions are kept.",
      ),
    );
    if (!answer.confirmed) {
      return;
    }
    await pages.clearData(site ? host : null);
    if (site) {
      for (final id in state.loaded) {
        if (hostOf(id) == host) {
          await pages.reload(id);
        }
      }
    }
  }

  Future<void> _find() async {
    await ui().fire(commandBarClosed, null).settled;
    await ui().fire(sheetClosed, null).settled;
    await ui().fire(findOpened, null).settled;
  }

  Future<void> _onShown(Future<void> Function(String tab) act) async {
    final tab = runtime.shownTab;
    if (tab != null) {
      await act(tab);
    }
  }

  var _replacing = false;

  String? get _shownUrl {
    final tab = runtime.shownTab;
    return tab == null ? null : state.tab(tab)?.url;
  }

  @override
  Future<void> openCommandBar(String? query) async {
    _replacing = query != null && runtime.shownTab != null;
    await ui().fire(sheetClosed, null).settled;
    await ui().fire(commandBarOpened, (query: query, standalone: true)).settled;
  }

  @override
  Future<void> openPage(String url, {bool select = true}) async {
    final tab = runtime.shownTab;
    if (_replacing && tab != null) {
      _replacing = false;
      await pages.navigate(tab, url);
    } else {
      await super.openPage(url, select: select);
    }
  }

  Future<void> _private() async {
    final private = core.Space.incognito(core.Ids.fresh());
    await scope.fire(core.spaceCreated, private).settled;
    await switchSpace(private.id);
    await openCommandBar(null);
  }

  Future<void> _panel(Panel shown) async {
    await ui().fire(sheetOpened, null).settled;
    await panelToggled(ui(), shown).settled;
  }

  @override
  Future<void> performElsewhere(String action) => switch (action) {
    "newTab" => openCommandBar(null),
    "commandBar" => openCommandBar(_shownUrl),
    "nextTab" => stepTab(1),
    "previousTab" => stepTab(-1),
    "toggleArchive" => _panel(Panel.archive),
    "settings" => _panel(Panel.settings),
    "toggleSidebar" => ui().fire(sheetOpened, null).settled,
    "newPrivateSpace" => _private(),
    "makeDefaultBrowser" => pages.claimDefault(),
    "findInPage" => _find(),
    "blockerSite" => _blockerSite(),
    "blockerSettings" => _blockerSettings(),
    "clearSiteData" => _clear(site: true),
    "clearAllData" => _clear(site: false),
    "desktopSite" => _onShown(
      (tab) => pages.desktop(tab, !runtime.desktopOn(tab)),
    ),
    _ => Future<void>.value(),
  };

  @override
  Future<void> goBack() => _onShown(pages.goBack);

  @override
  Future<void> goForward() => _onShown(pages.goForward);

  @override
  Future<void> reload() => _onShown(pages.reload);

  @override
  Future<void> haptic(String kind) => HapticFeedback.selectionClick();

  @override
  Future<void> hoverTab(String? id, double top) async {}

  @override
  Future<void> selectionShown(double top, double height) async {}

  @override
  Future<void> dragWindow() async {}

  @override
  Future<void> panelShown(bool shown, bool wide) async {}

  @override
  Future<void> overlayDone(int generation) async {}

  @override
  Future<void> preconnect(String resultId, String query) async {}

  @override
  Future<void> trace(String label) async {}
}

final mobileHost = Store<MobileHost>.accum(
  (_) => throw StateError("the mobile app supplies its host"),
);
