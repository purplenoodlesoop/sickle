import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

void main() {
  test("opening selects at the bottom of Today", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.open("b");
    expect(scope.first.todayTabs.map((t) => t.id), ["a", "b"]);
    expect(scope.first.selected, "b");
  });

  test("moving the selected tab keeps it selected", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.open("b");
    await scope.fire(tabMovedToToday, (id: "b", space: home, index: 2)).settled;
    expect(scope.first.todayTabs.map((t) => t.id), ["a", "b"]);
    expect(scope.first.selected, "b");
    await scope.fire(tabMoved, (
      id: "b",
      space: home,
      to: const Placement(Slot.root(), 0),
    )).settled;
    expect(scope.first.selected, "b");
  });

  test("pinning sets home and moves the tab to the end of Pinned", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.fire(tabPinned, "a").settled;
    expect(scope.first.today, isEmpty);
    expect(scope.first.pinned.allTabs.map((t) => t.id), ["a"]);
    expect(scope.first.pinned.tab("a")?.home, url);
    expect(scope.state.tierOf("a"), Tier.pinned);
  });

  test("a tab navigated away from home resets to it", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.fire(tabPinned, "a").settled;
    await scope.fire(tabNavigated, (
      id: "a",
      url: "https://example.com/elsewhere",
      title: "Elsewhere",
    )).settled;
    expect(scope.state.tab("a")?.awayFromHome, isTrue);
    await scope.fire(homeReset, "a").settled;
    expect(scope.state.tab("a")?.url, url);
    expect(scope.state.tab("a")?.awayFromHome, isFalse);
  });

  test("closing a Today tab archives it and selects the neighbour", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.open("b");
    await scope.close("b", live: ["a"]);
    expect(scope.first.todayTabs.map((t) => t.id), ["a"]);
    expect(scope.first.selected, "a");
    expect(scope.state.archive.map((e) => e.tab.id), ["b"]);
  });

  test("closing a Pinned tab keeps it and selects the most recent", () async {
    final scope = await browsing();
    await scope.open("pinned");
    await scope.fire(tabPinned, "pinned").settled;
    await scope.open("other");
    await scope.fire(tabPinned, "other").settled;
    await scope.open("today");
    await scope.fire(tabSelected, (
      id: "other",
      at: now.add(const Duration(seconds: 1)),
    )).settled;
    await scope.fire(tabSelected, (
      id: "pinned",
      at: now.add(const Duration(seconds: 2)),
    )).settled;
    final built = scope.state;
    await scope.close(
      "pinned",
      at: now.add(const Duration(seconds: 3)),
      live: ["other", "today"],
    );
    expect(scope.state.tierOf("pinned"), Tier.pinned);
    expect(scope.first.selected, "other");
    expect(scope.state.archive, isEmpty);
    final alone = await browsing(built);
    await alone.close("today");
    await alone.close("other");
    await alone.close("pinned");
    expect(alone.first.selected, isNull);
  });

  test("navigating without a title keeps it on the same page", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.fire(tabTitled, (id: "a", title: "Example")).settled;
    final titled = scope.state;
    await scope.fire(tabNavigated, (id: "a", url: url, title: "")).settled;
    expect(scope.state.tab("a")?.title, "Example");
    final other = await browsing(titled);
    await other.fire(tabNavigated, (
      id: "a",
      url: "https://example.com/other",
      title: "",
    )).settled;
    expect(other.state.tab("a")?.title, "");
  });

  test("Favorites leave the Space and come back to Today", () async {
    final scope = await browsing();
    await scope.open("a");
    await scope.fire(tabFavorited, "a").settled;
    expect(scope.state.tierOf("a"), Tier.favorites);
    expect(scope.first.tab("a"), isNull);
    await scope.fire(tabUnfavorited, (id: "a", into: home)).settled;
    expect(scope.state.tierOf("a"), Tier.today);
    expect(scope.state.tab("a")?.home, isNull);
  });

  test("moving to another Space lands in its Today", () async {
    final scope = await browsing();
    await scope
        .fire(spaceCreated, const Space(id: "work", name: "Work"))
        .settled;
    await scope.open("a");
    await scope.fire(tabPinned, "a").settled;
    await scope.fire(tabMovedToSpace, (id: "a", space: "work")).settled;
    expect(scope.state.space(home)?.tab("a"), isNull);
    expect(scope.state.space("work")?.todayTabs.map((t) => t.id), ["a"]);
    expect(scope.state.tab("a")?.home, isNull);
  });

  test("Favorites reorder by drop", () async {
    final scope = await browsing();
    for (final id in ["a", "b", "c"]) {
      await scope.open(id, select: false);
      await scope.fire(tabFavorited, id).settled;
    }
    final built = scope.state;
    expect(built.favorites.map((t) => t.id), ["a", "b", "c"]);
    Future<IList<String>> reordered(String id, int to) async {
      final fresh = await browsing(built);
      await fresh.fire(favoriteReordered, (id: id, to: to)).settled;
      return fresh.state.favorites.map((t) => t.id).toIList();
    }

    expect(await reordered("a", 2), ["b", "a", "c"]);
    expect(await reordered("c", 0), ["c", "a", "b"]);
    expect(await reordered("a", 3), ["b", "c", "a"]);
  });
}
