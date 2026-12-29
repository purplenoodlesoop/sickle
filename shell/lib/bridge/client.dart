import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/settings/store/boosts.dart";
import "package:shell/sidebar/model/panel.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/store/rename.dart";

class SidebarClientImpl implements SidebarClient {
  const SidebarClientImpl(this.scope);

  final Scope scope;

  void install(String suffix) =>
      SidebarClient.setUp(this, messageChannelSuffix: suffix);

  void uninstall(String suffix) =>
      SidebarClient.setUp(null, messageChannelSuffix: suffix);

  @override
  void renderDownloads(List<DownloadView> rendered) {
    scope
      ..read(downloads)
      ..fire(downloadsRendered, rendered);
  }

  @override
  void renderExtensions(List<ExtensionView> rendered) {
    scope
      ..read(extensions)
      ..fire(extensionsRendered, rendered);
  }

  @override
  Future<void> windowShows(String spaceId) =>
      scope.fire(windowShown, spaceId).settled;

  @override
  void closePanel() => panelClosed(scope);

  @override
  void focusRename(String tabId) => renameAsked(scope, tabId);

  @override
  void toggleArchive() => panelToggled(scope, Panel.archive);

  @override
  void toggleSettings() => panelToggled(scope, Panel.settings);

  @override
  void toggleBoosts() => panelToggled(scope, Panel.boosts);

  @override
  void boostsChanged() => boostsAsked(scope);
}
