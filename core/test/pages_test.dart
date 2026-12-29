import "package:caffeine/caffeine.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

const elsewhere = "https://example.com/other";

Future<Scope> opened([Engine? engine]) async {
  final scope = await browsing(null, engine);
  await scope.open("a");
  return scope;
}

Future<Scope> asleep(Scope scope, String id, [Engine? engine]) =>
    browsing(scope.state.unloading([id]), engine);

void main() {
  test("opening loads the tab", () async {
    final scope = await browsing();
    final paging = await scope.paging(() => scope.open("a", select: false));
    expect(paging.loaded, {"a"});
    expect(paging.unloaded, isEmpty);
  });

  test("closing a Today tab unloads it as it archives", () async {
    final scope = await opened();
    final paging = await scope.paging(() => scope.close("a"));
    expect(scope.state.tab("a"), isNull);
    expect(paging.unloaded, {"a"});
  });

  test("closing a Pinned tab unloads it and keeps it", () async {
    final scope = await opened();
    await scope.fire(tabPinned, "a").settled;
    final paging = await scope.paging(() => scope.close("a"));
    expect(scope.state.tab("a"), isNotNull);
    expect(paging.unloaded, {"a"});
  });

  test("removing a Space unloads every tab in it", () async {
    final scope = await opened();
    await scope.open("b", select: false);
    final paging = await scope.paging(
      () => scope.fire(spaceRemoved, home).settled,
    );
    expect(paging.unloaded, {"a", "b"});
  });

  test("returning home navigates the page", () async {
    final recorder = RecordingEngine();
    final scope = await opened(recorder);
    await scope.fire(homeSet, "a").settled;
    await scope.fire(tabNavigated, (
      id: "a",
      url: elsewhere,
      title: "Other",
    )).settled;
    await scope.fire(homeReset, "a").settled;
    expect(recorder.calls, ["navigate a $url"]);
    expect(scope.state.tab("a")?.url, url);
  });

  test("renaming touches no page", () async {
    final scope = await opened();
    final paging = await scope.paging(
      () => scope.fire(tabRenamed, (id: "a", name: "Named")).settled,
    );
    expect(paging.loaded, isEmpty);
    expect(paging.unloaded, isEmpty);
  });

  test("selecting a sleeping tab loads it", () async {
    final built = await opened();
    await built.open("b", select: false);
    final scope = await asleep(built, "b");
    expect(
      (await scope.paging(
        () => scope.fire(tabSelected, (id: "b", at: now)).settled,
      )).loaded,
      {"b"},
    );
    expect(
      (await scope.paging(
        () => scope.fire(tabSelected, (id: "b", at: now)).settled,
      )).loaded,
      isEmpty,
    );
  });

  test("a tick unloads idle tabs but not shown or playing ones", () async {
    final scope = await opened();
    await scope.open("idle", select: false);
    await scope.open("playing", select: false);
    final paging = await scope.paging(
      () => scope.tick(
        now.add(const Duration(hours: 3)),
        live: ["a", "idle", "playing"],
        playing: ["playing"],
      ),
    );
    expect(paging.unloaded, {"idle"});
  });

  test("a selected split keeps both panes loaded", () async {
    final scope = await opened();
    await scope.open("b", select: false);
    await scope.fire(splitCreated, (first: "a", second: "b", id: "sp")).settled;
    final later = now.add(const Duration(hours: 3));
    await scope.fire(tabSelected, (id: "sp", at: later)).settled;
    final paging = await scope.paging(
      () => scope.tick(later.add(const Duration(minutes: 1)), live: ["a", "b"]),
    );
    expect(paging.unloaded, isEmpty);
  });

  test(
    "closing a Pinned split unloads its panes and keeps their homes",
    () async {
      final scope = await opened();
      await scope.open("b", select: false);
      await scope.fire(splitCreated, (
        first: "a",
        second: "b",
        id: "sp",
      )).settled;
      await scope.fire(tabPinned, "sp").settled;
      expect(scope.state.tierOf("sp"), Tier.pinned);
      final paging = await scope.paging(
        () => scope.close("sp", live: ["a", "b"]),
      );
      expect(paging.unloaded, {"a", "b"});
      expect(scope.state.tab("a")?.home, isNotNull);
      expect(scope.state.tierOf("a"), Tier.pinned);
      expect(scope.first.selected, isNull);
    },
  );

  test("closing never wakes a sleeping tab", () async {
    final built = await opened();
    await built.fire(tabOpened, (
      tab: tab("sleeping", at: now.subtract(const Duration(minutes: 1))),
      space: home,
      select: false,
    )).settled;
    final scope = await asleep(built, "sleeping");
    final paging = await scope.paging(() => scope.close("a", live: ["a"]));
    expect(paging.loaded, isEmpty);
    expect(paging.unloaded, {"a"});
    expect(scope.first.selected, isNull);
  });

  test("blocking changes reach the tabs of that host", () async {
    final recorder = RecordingEngine();
    final scope = await opened(recorder);
    await scope.fire(blockingSet, (
      host: "example.com",
      enabled: false,
    )).settled;
    await scope.fire(blockingPausedSet, true).settled;
    await scope.fire(autoplaySet, (host: "example.com", allowed: true)).settled;
    expect(recorder.calls, ["reblock a", "reblock null", "recreate a"]);
  });

  test("idle time runs from when a tab was last shown", () async {
    final scope = await opened();
    await scope.open("b", select: false);
    final hoursLater = now.add(const Duration(hours: 5));
    await scope.tick(hoursLater, live: ["a", "b"]);
    await scope.fire(tabSelected, (id: "b", at: hoursLater)).settled;
    final paging = await scope.paging(
      () => scope.tick(
        hoursLater.add(const Duration(minutes: 1)),
        live: ["a", "b"],
      ),
    );
    expect(paging.unloaded, isNot(contains("a")));
  });

  test("Pinned tabs keep their interval on battery", () async {
    final built = await opened();
    await built.fire(tabPinned, "a").settled;
    await built.open("today");
    await built.fire(tabSelected, (id: "today", at: now)).settled;
    Future<Set<String>> unloadedAt(Duration after) async {
      final scope = await browsing(built.state);
      return (await scope.paging(
        () =>
            scope.tick(now.add(after), live: ["a", "today"], constrained: true),
      )).unloaded;
    }

    expect(await unloadedAt(const Duration(hours: 4)), isNot(contains("a")));
    expect(await unloadedAt(const Duration(hours: 13)), contains("a"));
  });

  test("a page loaded outside the list still unloads when idle", () async {
    final built = await opened();
    await built.open("woken", select: false);
    final scope = await asleep(built, "woken");
    final paging = await scope.paging(
      () => scope.tick(now.add(const Duration(hours: 3)), live: ["a", "woken"]),
    );
    expect(scope.state.loaded, isNot(contains("woken")));
    expect(paging.unloaded, isEmpty);
  });
}
