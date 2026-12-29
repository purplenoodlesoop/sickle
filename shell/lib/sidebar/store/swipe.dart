import "dart:async";

import "dart:math";
import "dart:ui";

import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/sidebar_views.dart";
import "package:shell/sidebar/model/swipe.dart";

final panStarted = Event<void>();
final panMoved = Event<Offset>();
final panEnded = Event<double>();
final wheelMoved = Event<({Offset delta, double width})>();
final swipeSettled = Event<void>();

const swipeCooldown = Duration(milliseconds: 800);
const wheelRelease = Duration(milliseconds: 150);

final swipe = Store<SpaceSwipe>.accum((ctx) {
  ctx
    ..on(spaceRendered).set(
      (view) => ctx.current.shown(
        view.spaceId,
        leaving: ctx.read(tiers),
        order: ctx.read(spaces),
      ),
    )
    ..on(panStarted).set((_) => ctx.current.copyWith(coolUntil: null))
    ..on(panMoved).set((delta) => ctx.current.moved(delta))
    ..on(panEnded).parallel((width) async* {
      yield* ctx.released(width);
    })
    ..on(wheelMoved).restart((move) async* {
      if (ctx.current.coolingAt(DateTime.now())) {
        return;
      }
      yield (state) => state.moved(move.delta);
      await Future<void>.delayed(wheelRelease);
      yield* ctx.released(move.width);
    })
    ..on(swipeSettled).set((_) => ctx.current.settled());
  // The store is made on the first swipe, after the window already said which
  // Space is shown, so it starts from that Space rather than from none.
  final view = ctx.read(spaceView);
  return view == null
      ? SpaceSwipe.idle
      : SpaceSwipe.idle.shown(
          view.spaceId,
          leaving: ctx.read(tiers),
          order: ctx.read(spaces),
        );
});

extension on StoreAcc<SpaceSwipe> {
  Stream<Edit<SpaceSwipe>> released(double width) async* {
    final state = current;
    if (!state.releasable) {
      return;
    }
    final offset = switch (state.phase) {
      SwipeDragging(:final offset) => offset,
      _ => 0.0,
    };
    final target = read(spaces).neighbour(state.shownId, offset < 0 ? 1 : -1);
    if (offset.abs() < min(width / 3, 110) || target == null) {
      yield (_) => state.snappedBack();
      return;
    }
    yield (_) => state.committed(
      target,
      leaving: read(tiers),
      until: DateTime.now().add(swipeCooldown),
    );
    await read(host).haptic("swipe");
    await read(host).switchSpace(target);
  }
}

final spaceTiers = Store<IMap<String, TiersView>>.accum((ctx) {
  ctx
    ..on(tiersRendered).parallel((rendered) async* {
      final id = ctx.read(spaceView)?.spaceId;
      if (id != null) {
        yield (now) => now.add(id, rendered);
      }
    })
    ..on(spaceRendered).restart((_) async* {
      yield* ctx.prefetched();
    })
    ..on(spacesRendered).restart((_) async* {
      yield* ctx.prefetched();
    })
    ..on(panStarted).restart((_) async* {
      yield* ctx.prefetched();
    });
  return const IMapConst({});
});

extension on StoreAcc<IMap<String, TiersView>> {
  Stream<Edit<IMap<String, TiersView>>> prefetched() async* {
    final shown = read(spaceView)?.spaceId;
    final order = read(spaces);
    for (final step in const [-1, 1]) {
      final id = order.neighbour(shown, step);
      if (id == null || id == shown) {
        continue;
      }
      final port = read(corePort);
      final fetched = SidebarViews(port.state, port.pageFacts).of(id);
      if (fetched != null) {
        yield (now) => now.add(id, fetched.tiers);
      }
    }
  }
}

extension Swiping on Scope {
  void panBegan() {
    this
      ..read(swipe)
      ..read(spaceTiers);
    fire(panStarted, null);
  }

  void panDragged(Offset delta) {
    read(swipe);
    fire(panMoved, delta);
  }

  void panReleased(double width) {
    read(swipe);
    fire(panEnded, width);
  }

  void wheeled(Offset delta, double width) {
    this
      ..read(swipe)
      ..read(spaceTiers);
    fire(wheelMoved, (delta: delta, width: width));
  }
}
