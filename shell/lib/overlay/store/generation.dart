import "package:caffeine/caffeine.dart";

final overlayOpened = Event<int>();

final overlayGeneration = Store<int>.accum((ctx) {
  ctx.on(overlayOpened).set((generation) => generation);
  return 0;
});

final revealed = Event<void>();

final reveals = Store<int>.accum((ctx) {
  ctx.on(revealed).set((_) => ctx.current + 1);
  return 0;
});
