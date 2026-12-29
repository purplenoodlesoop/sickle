import "dart:convert";

import "package:caffeine/caffeine.dart";
import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

Future<Scope> twoTabs() async {
  final scope = await browsing();
  await scope.open("first");
  await scope.open("second", select: false);
  return scope;
}

extension on Scope {
  Future<void> split() =>
      fire(splitCreated, (first: "first", second: "second", id: "sp")).settled;
}

void main() {
  test("splitting replaces the anchor and removes the joined tab", () async {
    final scope = await twoTabs();
    await scope.split();
    final created = scope.first.today.map((i) => i.asSplit).nonNulls.first;
    expect(created.panes.map((t) => t.id), ["first", "second"]);
    expect(scope.first.today, hasLength(1));
    expect(scope.first.selected, "sp");
    expect(scope.state.tab("second")?.id, "second");
    expect(scope.state.tierOf("second"), Tier.today);
  });

  test("popping a pane turns a two-pane split back into tabs", () async {
    final scope = await twoTabs();
    await scope.split();
    await scope.fire(panePopped, "second").settled;
    expect(scope.first.today.map((i) => i.asTab?.id).nonNulls, [
      "first",
      "second",
    ]);
    expect(scope.first.today.map((i) => i.asSplit).nonNulls, isEmpty);
    expect(scope.first.selected, "second");
  });

  test("adding stops at four panes", () async {
    final scope = await twoTabs();
    await scope.split();
    for (final id in ["c", "d", "e", "f"]) {
      await scope.open(id, select: false);
      await scope.fire(addedToSplit, (tab: id, split: "sp")).settled;
    }
    expect(scope.state.split("sp")?.panes, hasLength(Split.capacity));
    expect(scope.first.today, hasLength(3));
  });

  test("focusing a pane selects its split", () async {
    final scope = await twoTabs();
    await scope.split();
    await scope.fire(tabSelected, (id: "first", at: now)).settled;
    await scope.fire(paneFocused, (pane: "second", at: now)).settled;
    expect(scope.first.selected, "sp");
    expect(scope.state.split("sp")?.focused, "second");
  });

  test("closing a Today split archives every pane", () async {
    final scope = await twoTabs();
    await scope.split();
    await scope.close("sp");
    expect(scope.first.today, isEmpty);
    expect(scope.state.archive.map((e) => e.tab.id).toSet(), {
      "first",
      "second",
    });
  });

  test("a folder becomes a split and back", () async {
    final scope = await twoTabs();
    await scope.fire(folderCreated, (
      folder: const Folder(id: "pair", name: "Pair"),
      space: home,
      at: const Placement(Slot.root(), 0),
    )).settled;
    for (final (index, id) in ["first", "second"].indexed) {
      await scope.fire(tabMoved, (
        id: id,
        space: home,
        to: Placement(const Slot.folder("pair"), index),
      )).settled;
    }
    await scope.fire(folderSplit, "pair").settled;
    final created = scope.first.pinned.map((i) => i.asSplit).nonNulls.first;
    expect(created.panes.map((t) => t.id), ["first", "second"]);
    expect(scope.first.pinned.map((i) => i.asFolder).nonNulls, isEmpty);
    await scope.fire(splitFolded, created.id).settled;
    expect(
      scope.first.pinned
          .map((i) => i.asFolder)
          .nonNulls
          .first
          .tabs
          .map((t) => t.id),
      ["first", "second"],
    );
  });

  test("Today saved before splits existed still reads", () {
    final json =
        jsonDecode('''
[{"id":"s","name":"P","icon":"circle","archiveAfter":"day","archived":false,
  "pinned":[],"today":[{"id":"t","url":"https://example.com/","title":"T",
  "scrollY":0,"createdAt":"2026-01-01T00:00:00Z",
  "activatedAt":"2026-01-01T00:00:00Z"}]}]''')
            as List<Object?>;
    final space = Space.fromJson(json.first! as Map<String, Object?>);
    expect(space.todayTabs.map((t) => t.title), ["T"]);
  });
}
