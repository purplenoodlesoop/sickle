import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

void main() {
  final later = now.add(const Duration(hours: 25));

  test("a tick keeps playing tabs and archives idle Today splits", () async {
    final scope = await browsing();
    for (final id in ["playing", "first", "second"]) {
      await scope.open(id, select: false);
    }
    await scope.fire(splitCreated, (
      first: "first",
      second: "second",
      id: "sp",
    )).settled;
    await scope.open("selected");
    await scope.tick(later, playing: ["playing"]);
    expect(scope.first.todayTabs.map((t) => t.id), ["playing", "selected"]);
    expect(scope.state.archive.map((e) => e.tab.id).toSet(), {
      "first",
      "second",
    });
  });

  test(
    "a tick archives expired Today tabs but not selected or localhost",
    () async {
      final scope = await browsing();
      await scope.open("old", select: false);
      await scope.fire(tabOpened, (
        tab: tab("local", address: "http://localhost:3000/"),
        space: home,
        select: false,
      )).settled;
      await scope.open("selected");
      await scope.tick(later);
      expect(scope.first.todayTabs.map((t) => t.id).toSet(), {
        "local",
        "selected",
      });
      expect(scope.state.archive.map((e) => e.tab.id), ["old"]);
    },
  );

  test("restoring puts the tab back in its Space and selects it", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.fire(tabArchived, (id: "a", at: now)).settled;
    await scope.fire(tabRestored, (id: "a", at: now)).settled;
    expect(scope.first.todayTabs.map((t) => t.id), ["a"]);
    expect(scope.first.selected, "a");
    expect(scope.state.archive, isEmpty);
  });

  test("the archive is purged after its retention", () async {
    final scope = await browsing();
    await scope.open("a", select: false);
    await scope.fire(tabArchived, (id: "a", at: now)).settled;
    await scope.tick(now.add(const Duration(days: 91)));
    expect(scope.state.archive, isEmpty);
  });

  test("folders nest and deleting one archives its tabs", () async {
    final scope = await browsing();
    await scope.fire(folderCreated, (
      folder: const Folder(id: "reading", name: "Reading"),
      space: home,
      at: const Placement(Slot.root(), 0),
    )).settled;
    await scope.fire(folderCreated, (
      folder: const Folder(id: "deep", name: "Deep"),
      space: home,
      at: const Placement(Slot.folder("reading"), 0),
    )).settled;
    await scope.open("a");
    await scope.fire(tabMoved, (
      id: "a",
      space: home,
      to: const Placement(Slot.folder("deep"), 0),
    )).settled;
    expect(scope.first.pinned.folder("deep")?.tabs.map((t) => t.id), ["a"]);
    expect(scope.state.tab("a")?.home, url);
    await scope.fire(folderDeleted, (id: "reading", at: now)).settled;
    expect(scope.first.pinned, isEmpty);
    expect(scope.state.archive.map((e) => e.tab.id), ["a"]);
  });

  test("selecting a tab inside collapsed folders expands them", () async {
    final inner = Folder(
      id: "inner",
      name: "Inner",
      items: IList([Item.tab(tab("a"))]),
    ).toggled;
    final outer = Folder(
      id: "outer",
      name: "Outer",
      items: IList([Item.folder(inner)]),
    ).toggled;
    final scope = await browsing();
    await scope.fire(folderCreated, (
      folder: outer,
      space: home,
      at: const Placement(Slot.root(), 0),
    )).settled;
    expect(scope.first.pinned.folder("outer")?.collapsed, isTrue);
    await scope.fire(tabSelected, (id: "a", at: now)).settled;
    expect(scope.first.selected, "a");
    expect(scope.first.pinned.folder("outer")?.collapsed, isFalse);
    expect(scope.first.pinned.folder("inner")?.collapsed, isFalse);
  });

  test("history merges repeat visits and keeps its limit", () async {
    final initial = State.initial(home);
    final scope = await browsing(
      initial.withSettings(initial.settings.copyWith(historyLimit: 2)),
    );
    const other = "https://example.org/";
    await scope.fire(pageVisited, (url: url, title: "One", at: now)).settled;
    await scope.fire(pageVisited, (url: other, title: "Two", at: now)).settled;
    await scope.fire(pageVisited, (
      url: url,
      title: "",
      at: now.add(const Duration(seconds: 1)),
    )).settled;
    await scope.fire(pageVisited, (
      url: "https://example.net/",
      title: "Three",
      at: now,
    )).settled;
    final history = scope.state.history;
    expect(history, hasLength(2));
    expect(history.firstWhere((h) => h.url == url).visits, 2);
    expect(history.firstWhere((h) => h.url == url).title, "One");
    expect(history.where((h) => h.url == other), isEmpty);
  });

  test("the last live Space cannot be archived", () async {
    final scope = await browsing();
    await scope.fire(spaceArchived, home).settled;
    expect(scope.state.liveSpaces, hasLength(1));
  });

  test(
    "a tab holding unsaved input is neither archived nor put to sleep",
    () async {
      final scope = await browsing();
      await scope.open("typing", select: false);
      await scope.open("idle", select: false);
      await scope.open("selected");
      await scope.fire(minuteTicked, (
        at: later,
        live: ISet(const ["typing", "idle", "selected"]),
        playing: const ISetConst<String>({}),
        holding: ISet(const ["typing"]),
        constrained: false,
        strain: noStrain,
      )).settled;
      expect(scope.state.archive.map((e) => e.tab.id), ["idle"]);
      expect(scope.state.loaded, isNot(contains("idle")));
      expect(scope.state.loaded, contains("typing"));
    },
  );
}
