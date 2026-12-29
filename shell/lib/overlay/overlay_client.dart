import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/trace.dart";
import "package:shell/command_bar/store/command_bar.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/overlay/model/menu.dart";
import "package:shell/overlay/model/preview.dart";
import "package:shell/overlay/store/generation.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/overlay/store/preview.dart";
import "package:shell/overlay/store/switcher.dart";

class OverlayClientImpl implements OverlayClient {
  const OverlayClientImpl(this.scope);

  final Scope scope;

  void install(String suffix) =>
      OverlayClient.setUp(this, messageChannelSuffix: suffix);

  void uninstall(String suffix) =>
      OverlayClient.setUp(null, messageChannelSuffix: suffix);

  @override
  void openMenu(String kind, String id, double x, double y, int generation) {
    scope
      ..read(overlayGeneration)
      ..read(menu)
      ..fire(overlayOpened, generation)
      ..fire(menuOpened, MenuRequest(MenuKind.values.byName(kind), id, x, y));
  }

  @override
  Future<void> showsSpace(String spaceId) =>
      scope.fire(windowShown, spaceId).settled;

  @override
  void previewTab(String? tabId, double x, double y) {
    scope
      ..read(preview)
      ..fire(
        previewRequested,
        tabId == null ? null : PreviewRequest(tabId, x, y),
      );
  }

  @override
  void openCommandBar(String? query, bool standalone, int generation) {
    scope
      ..trace("open received")
      ..read(overlayGeneration)
      ..read(commandBar)
      ..fire(overlayOpened, generation)
      ..fire(commandBarOpened, (query: query, standalone: standalone));
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scope.trace("frame after open"),
    );
  }

  @override
  void switcherStep(int step, int generation) {
    scope
      ..read(overlayGeneration)
      ..read(switcher)
      ..fire(overlayOpened, generation)
      ..fire(switcherStepped, step);
  }

  @override
  void switcherCommit() => switcherCommitted(scope);

  @override
  void switcherClose() => switcherClosed(scope);

  @override
  Future<void> settle() async {
    scope
      ..trace("settle received")
      ..fire(revealed, null);
    SchedulerBinding.instance.scheduleForcedFrame();
    await WidgetsBinding.instance.endOfFrame;
    scope.trace("settle frame done");
  }

  @override
  void dismiss() {
    commandBarClosed(scope);
    switcherCancelled(scope);
    menuClosed(scope);
  }
}
