import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/model/hover.dart";

final hoverChanged = Event<Hover?>();

/// The pointer left a tab's row. It clears the hover only if that tab still
/// holds it, so a late exit from the row just left never wipes out the row
/// just entered.
final hoverLeft = Event<String>();

/// The sidebar list started (true) or stopped (false) scrolling.
final sidebarScrolled = Event<bool>();

/// While the list scrolls, rows sliding under a still pointer are not hovers:
/// each would open a preview beside the sidebar and stutter the scroll.
final sidebarScrolling = Store<bool>.accum((ctx) {
  ctx.on(sidebarScrolled).set((moving) => moving);
  return false;
});

/// The tab under the pointer, whose row shows its trailing button. A row that
/// slides under a still pointer while the list scrolls is remembered, and when
/// the scroll stops it shows its button, so the row under the pointer never
/// sits without one; it asks for no preview until the pointer itself moves.
final hoveredTabId = Store<String?>.accum((ctx) {
  Hover? under;
  ctx.on(hoverChanged).parallel((hover) async* {
    under = hover;
    if (hover != null && ctx.read(sidebarScrolling)) {
      return;
    }
    yield (_) => hover?.tabId;
    unawaited(ctx.read(host).hoverTab(hover?.tabId, hover?.top ?? 0));
  });
  ctx.on(hoverLeft).parallel((id) async* {
    if (under?.tabId == id) {
      under = null;
    }
    if (ctx.current == id) {
      yield (_) => null;
      unawaited(ctx.read(host).hoverTab(null, 0));
    }
  });
  ctx.on(sidebarScrolled).parallel((moving) async* {
    if (moving && ctx.current != null) {
      yield (_) => null;
      unawaited(ctx.read(host).hoverTab(null, 0));
    } else if (!moving) {
      yield (_) => under?.tabId;
    }
  });
  ctx.on(closePressed).parallel((id) async* {
    if (ctx.current == id) {
      yield (_) => null;
      unawaited(ctx.read(host).hoverTab(null, 0));
    }
  });
  return null;
});
