import "package:caffeine/caffeine.dart";
import "package:shell/sidebar/model/drag.dart";

final dragStarted = Event<void>();

final dragEnded = Event<void>();

final dragging = Store<bool>.accum((ctx) {
  ctx
    ..on(dragStarted).set((_) => true)
    ..on(dragEnded).set((_) => false);
  return false;
});

final dropHovered = Event<DropSpot?>();

final dropHover = Store<DropSpot?>.accum((ctx) {
  ctx
    ..on(dropHovered).parallel((spot) async* {
      if (spot != ctx.current) {
        yield (_) => spot;
      }
    })
    ..on(dragStarted).set((_) => null)
    ..on(dragEnded).set((_) => null);
  return null;
});
