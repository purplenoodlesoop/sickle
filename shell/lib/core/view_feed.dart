import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/foundation.dart" show listEquals;
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/sidebar_views.dart";

final windowShown = Event<String>();

final coreChanged = Event<void>();

final windowSpace = Store<String?>.accum((ctx) {
  ctx.on(windowShown).set((id) => id);
  return null;
});

final viewFeed = Store<SidebarSlices?>.accum((ctx) {
  ctx
    ..read(windowSpace)
    ..read(spaceView)
    ..read(tiers)
    ..read(spaces)
    ..read(archive)
    ..read(playingTabs);
  final listening = ctx
      .read(corePort)
      .changes
      .listen((_) => ctx.fire(coreChanged, null));

  Stream<Edit<SidebarSlices?>> rendered(String? id) async* {
    final port = ctx.read(corePort);
    final next = id == null
        ? null
        : SidebarViews(port.state, port.pageFacts).of(id);
    final last = ctx.current;
    if (next == null) {
      return;
    }
    if (last?.space != next.space) {
      await ctx.fire(spaceRendered, next.space).settled;
    }
    if (last?.tiers != next.tiers) {
      await ctx.fire(tiersRendered, next.tiers).settled;
    }
    if (!listEquals(last?.spaces, next.spaces)) {
      await ctx.fire(spacesRendered, next.spaces).settled;
    }
    if (!listEquals(last?.archive, next.archive)) {
      await ctx.fire(archiveRendered, next.archive).settled;
    }
    if (!listEquals(last?.playing, next.playing)) {
      await ctx.fire(playingRendered, next.playing).settled;
    }
    yield (_) => next;
  }

  ctx
    ..on(windowShown).queue(rendered)
    ..on(coreChanged).queue((_) => rendered(ctx.read(windowSpace)))
    ..on(ctx.dispose).parallel((_) async* {
      await listening.cancel();
    });
  return null;
});
