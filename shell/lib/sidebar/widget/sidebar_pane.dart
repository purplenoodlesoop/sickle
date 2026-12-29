import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/gestures.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/store/swipe.dart";
import "package:shell/sidebar/store/width.dart";
import "package:shell/sidebar/widget/downloads_tray.dart";
import "package:shell/sidebar/widget/extensions_tray.dart";
import "package:shell/sidebar/widget/favorites_row.dart";
import "package:shell/sidebar/widget/flight_layer.dart";
import "package:shell/sidebar/widget/header_button.dart";
import "package:shell/sidebar/widget/media_tray.dart";
import "package:shell/sidebar/widget/space_carousel.dart";
import "package:shell/sidebar/widget/space_strip.dart";
import "package:shell/update/widget/update_notice.dart";

const titleBarInset = 38.0;

class SidebarPane extends StatelessWidget {
  const SidebarPane({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      widthMeasured(context.scope, constraints.maxWidth);
      return Listener(
        onPointerSignal: (signal) {
          if (signal case PointerScrollEvent(
            :final scrollDelta,
          ) when scrollDelta.dx.abs() > scrollDelta.dy.abs()) {
            context.scope.wheeled(-scrollDelta, constraints.maxWidth);
          }
        },
        onPointerPanZoomStart: (_) => context.scope.panBegan(),
        onPointerPanZoomUpdate: (event) =>
            context.scope.panDragged(event.panDelta),
        onPointerPanZoomEnd: (_) =>
            context.scope.panReleased(constraints.maxWidth),
        child: _TouchSwipe(
          width: constraints.maxWidth,
          child: FlightHost(
            child: FlightTracker(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!Device.phone) ...const [
                    _HeaderRow(),
                    _AddressRow(),
                    SizedBox(height: 8),
                  ],
                  if (!context.state(isPrivate)) ...[
                    const ExtensionsTray(),
                    const FavoritesRow(),
                    SizedBox(height: Device.phone ? 0 : 6),
                  ],
                  const Expanded(child: SpaceCarousel()),
                  const MediaTray(),
                  const DownloadsTray(),
                  const UpdateNotice(),
                  const SpaceStrip(),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _TouchSwipe extends StatelessWidget {
  const _TouchSwipe({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Device.phone) {
      return child;
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => context.scope.panBegan(),
      onHorizontalDragUpdate: (details) =>
          context.scope.panDragged(details.delta),
      onHorizontalDragEnd: (_) => context.scope.panReleased(width),
      child: child,
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  static double get trafficLights => Device.phone ? 8 : 76;

  @override
  Widget build(BuildContext context) {
    final tab = context.state(selectedTab);
    final api = context.state(host, listen: false);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => unawaited(api.dragWindow()),
      child: SizedBox(
        height: titleBarInset,
        child: Padding(
          padding: EdgeInsets.fromLTRB(trafficLights, 4, 6, 0),
          child: Row(
            children: [
              const Spacer(),
              HeaderButton(
                icon: Icons.arrow_back_ios_new,
                tooltip: "Back",
                enabled: tab?.canGoBack ?? false,
                motion: HeaderMotion.nudgeLeft,
                onTap: () => unawaited(api.goBack()),
              ),
              HeaderButton(
                icon: Icons.arrow_forward_ios,
                tooltip: "Forward",
                enabled: tab?.canGoForward ?? false,
                motion: HeaderMotion.nudgeRight,
                onTap: () => unawaited(api.goForward()),
              ),
              HeaderButton(
                icon: Icons.refresh,
                size: 18,
                tooltip: "Reload",
                enabled: tab != null,
                motion: HeaderMotion.spin,
                onTap: () => unawaited(api.reload()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow();

  @override
  Widget build(BuildContext context) {
    final tab = context.state(selectedTab);
    final api = context.state(host, listen: false);
    final label = tab == null ? "Search or enter address" : _host(tab.url);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Tooltip(
        message: tab?.url ?? "Open the Command Bar",
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => unawaited(api.openCommandBar(tab?.url)),
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: context.palette.raised,
              borderRadius: BorderRadius.circular(8),
              boxShadow: context.palette.lift,
            ),
            child: Row(
              children: [
                Icon(
                  tab == null ? Icons.search : Icons.lock_outline,
                  size: 13,
                  color: context.palette.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: tab == null
                          ? context.palette.muted
                          : context.palette.text,
                    ),
                  ),
                ),
                if (tab != null && tab.translated)
                  _TranslatedBadge(tabId: tab.id),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _host(String url) {
    final parsed = Uri.tryParse(url);
    final host = parsed?.host ?? "";
    return host.isEmpty ? url : host.replaceFirst("www.", "");
  }
}

class _TranslatedBadge extends StatelessWidget {
  const _TranslatedBadge({required this.tabId});

  final String tabId;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Tooltip(
      message: "Translated. Click to show the original",
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: () => unawaited(api.showOriginal(tabId)),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(Icons.translate, size: 13, color: context.palette.accent),
        ),
      ),
    );
  }
}

extension ScopeOf on BuildContext {
  Scope get scope => Caffeine.of(this);
}
