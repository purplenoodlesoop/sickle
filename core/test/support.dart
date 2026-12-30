import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";

final now = DateTime.utc(1970, 1, 12, 13, 46, 40);

const url = "https://example.com/";

const home = "home";

Tab tab(String id, {String address = url, DateTime? at}) =>
    Tab.opened(id: id, url: address, at: at ?? now);

Future<Scope> browsing([State? initial, Engine? with_]) async {
  final scope =
      Scope(
          overrides: {
            if (with_ != null)
              engine.overrideWith(Store<Engine>.accum((_) => with_)),
          },
        )
        ..read(world)
        ..read(engineCommands);
  await scope.fire(stateLoaded, initial ?? State.initial(home)).settled;
  return scope;
}

class RecordingEngine implements Engine {
  final calls = <String>[];

  @override
  Future<void> navigate(String tab, String url) async =>
      calls.add("navigate $tab $url");

  @override
  Future<void> recreate(String tab) async => calls.add("recreate $tab");

  @override
  Future<void> reblock(String? tab) async => calls.add("reblock $tab");
}

typedef Paging = ({Set<String> loaded, Set<String> unloaded});

extension Browsing on Scope {
  Future<Paging> paging(Future<void> Function() change) async {
    final before = state.loaded;
    await change();
    final after = state.loaded;
    return (
      loaded: after.removeAll(before).unlock,
      unloaded: before.removeAll(after).unlock,
    );
  }

  State get state => read(world);

  Space get first => state.spaces.first;

  Future<void> open(String id, {bool select = true, String space = home}) =>
      fire(tabOpened, (tab: tab(id), space: space, select: select)).settled;

  Future<void> close(
    String id, {
    DateTime? at,
    Iterable<String> live = const [],
  }) => fire(tabClosed, (id: id, at: at ?? now, live: live.toISet())).settled;

  Future<void> tick(
    DateTime at, {
    Iterable<String> live = const [],
    Iterable<String> playing = const [],
    Iterable<String> holding = const [],
    bool constrained = false,
    Strain strain = noStrain,
  }) => fire(minuteTicked, (
    at: at,
    live: live.toISet(),
    playing: playing.toISet(),
    holding: holding.toISet(),
    constrained: constrained,
    strain: strain,
  )).settled;
}
