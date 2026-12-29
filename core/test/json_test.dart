import "dart:convert";

import "package:sickle_core/sickle_core.dart";
import "package:test/test.dart";

import "support.dart";

void main() {
  test("Spaces come back from JSON as they went in", () async {
    final scope = await browsing();
    await scope.fire(folderCreated, (
      folder: const Folder(id: "reading", name: "Reading"),
      space: home,
      at: const Placement(Slot.root(), 0),
    )).settled;
    await scope.open("a");
    await scope.fire(tabMoved, (
      id: "a",
      space: home,
      to: const Placement(Slot.folder("reading"), 0),
    )).settled;
    await scope.fire(tabRenamed, (id: "a", name: "Mine")).settled;
    await scope.open("b");
    await scope.open("c", select: false);
    await scope.fire(splitCreated, (first: "b", second: "c", id: "sp")).settled;
    final written = jsonEncode(
      scope.state.spaces.map((s) => s.toJson()).toList(),
    );
    final read = (jsonDecode(written) as List<Object?>)
        .map((s) => Space.fromJson(s! as Map<String, Object?>))
        .toList();
    expect(read, scope.state.spaces.toList());
  });

  test("a tab is written in the shape the Mac app reads", () {
    final json = Item.tab(tab("a")).toJson();
    expect(jsonDecode(jsonEncode(json)), {
      "tab": {
        "_0": {
          "id": "a",
          "url": url,
          "createdAt": "1970-01-12T13:46:40Z",
          "activatedAt": "1970-01-12T13:46:40Z",
          "title": "",
          "scrollY": 0.0,
        },
      },
    });
  });
}
