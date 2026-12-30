import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

Strain strain({
  Shortage shortage = Shortage.none,
  Iterable<String> heavy = const [],
  Iterable<String> huge = const [],
  bool away = false,
}) => (
  shortage: shortage,
  heavy: heavy.toISet(),
  huge: huge.toISet(),
  away: away,
);

void main() {
  const live = ["favorite", "pinned", "today", "shown"];
  final soon = now.add(const Duration(minutes: 2));
  final later = now.add(const Duration(minutes: 11));

  Future<Scope> day([Engine? engine]) async {
    final scope = await browsing(null, engine);
    for (final id in live) {
      await scope.open(id, select: id == "shown");
    }
    await scope.fire(tabFavorited, "favorite").settled;
    await scope.fire(tabPinned, "pinned").settled;
    return scope;
  }

  Future<Set<String>> slept(
    DateTime at,
    Strain strain, {
    Iterable<String> playing = const [],
    Iterable<String> holding = const [],
  }) async {
    final scope = await day();
    final paging = await scope.paging(
      () => scope.tick(
        at,
        live: live,
        playing: playing,
        holding: holding,
        strain: strain,
      ),
    );
    return paging.unloaded;
  }

  test("a page nobody looks at sleeps once it takes too much", () async {
    final heavy = strain(heavy: ["favorite", "today", "shown"]);
    expect(await slept(later, heavy), {"favorite", "today"});
    expect(await slept(soon, heavy), isEmpty);
    expect(await slept(later, noStrain), isEmpty);
  });

  test("while memory is short everything out of sight sleeps", () async {
    final warned = strain(shortage: Shortage.warned);
    expect(await slept(later, warned), {"favorite", "pinned", "today"});
    expect(await slept(soon, warned), isEmpty);
    final critical = strain(shortage: Shortage.critical);
    expect(await slept(soon, critical), {"favorite", "pinned", "today"});
  });

  test("what plays or holds text stays awake whatever it takes", () async {
    final all = strain(shortage: Shortage.critical, heavy: live, huge: live);
    expect(await slept(later, all, playing: ["favorite"], holding: ["today"]), {
      "pinned",
    });
  });

  test("a page in sight is started anew only while nobody is there", () async {
    Future<List<String>> anew(
      Strain strain, {
      Iterable<String> holding = const [],
    }) async {
      final engine = RecordingEngine();
      final scope = await day(engine);
      await scope.tick(later, live: live, holding: holding, strain: strain);
      expect(scope.state.loaded, contains("shown"));
      return engine.calls;
    }

    final away = strain(heavy: live, huge: live, away: true);
    expect(await anew(away), ["recreate shown"]);
    expect(await anew(away, holding: ["shown"]), isEmpty);
    expect(await anew(strain(heavy: live, huge: live)), isEmpty);
    expect(await anew(strain(heavy: live, away: true)), isEmpty);
  });
}
