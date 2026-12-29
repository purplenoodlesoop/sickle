import "package:caffeine/caffeine.dart";
import "package:sickle_core/src/browser/space_rules.dart";
import "package:sickle_core/src/browser/stores.dart";
import "package:sickle_core/src/browser/tab_rules.dart";
import "package:sickle_core/src/state/state.dart";

extension Organising<T> on StoreAcc<T> {
  void follow<E>(
    Event<E> event,
    State Function(State state, E value) apply,
    T Function(State) part,
  ) => on(
    event,
  ).set((value) => part(read(world).changed((state) => apply(state, value))));

  void organise(T Function(State) part) => this
    ..followTabs(part)
    ..followFolders(part)
    ..followSplits(part)
    ..followArchive(part)
    ..followSpaces(part);
}
