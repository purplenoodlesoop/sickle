import "package:caffeine/caffeine.dart";

final renameAsked = Event<String>();

final renameEnded = Event<void>();

final renaming = Store<String?>.accum((ctx) {
  ctx
    ..on(renameAsked).set((id) => id)
    ..on(renameEnded).set((_) => null);
  return null;
});

final rowPressed = Event<String>();

final rowReleased = Event<String>();

const doubleClick = Duration(milliseconds: 350);

final lastPress = Store<({String id, DateTime at, bool released})?>.accum((
  ctx,
) {
  ctx
    ..on(rowPressed).parallel((id) async* {
      final now = DateTime.now();
      final previous = ctx.current;
      if (previous != null &&
          previous.id == id &&
          previous.released &&
          now.difference(previous.at) < doubleClick) {
        yield (_) => null;
        ctx.fire(renameAsked, id);
        return;
      }
      yield (_) => (id: id, at: now, released: false);
    })
    ..on(rowReleased).parallel((id) async* {
      final previous = ctx.current;
      if (previous != null && previous.id == id) {
        yield (_) => (id: previous.id, at: previous.at, released: true);
      }
    });
  return null;
});

extension Pressing on Scope {
  void pressed(String id) {
    read(lastPress);
    fire(rowPressed, id);
  }

  void released(String id) {
    read(lastPress);
    fire(rowReleased, id);
  }
}
