import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

final snapshotTaken = Event<({String tab, String path})>();

final pagePainted = Event<String>();

final tabSwipeMoved = Event<double>();

final tabSwipeReleased = Event<double>();

final snapshots = Store<IMap<String, String>>.accum((ctx) {
  ctx.on(snapshotTaken).set((taken) => ctx.current.add(taken.tab, taken.path));
  return const IMapConst({});
});
