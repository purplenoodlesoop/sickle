import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/command_bar/model/core_search.dart";
import "package:sickle_core/sickle_core.dart" as core;

import "support/core_fixture.dart";

void main() {
  test("every result kind of the core maps onto the bridge's", () {
    for (final kind in core.HitKind.values) {
      final result = core.SearchHit(id: "x", kind: kind, title: "t").result;
      expect(result.kind.name, kind.name);
    }
  });

  test("the window's index ranks through the core", () {
    final state = Fixture.home(
      today: IList([
        core.Item.tab(
          Fixture.tab("t", "https://r.example/").titled("Rust book"),
        ),
      ]),
    );
    final found = core.SearchEntries.of(
      state.searchIndex("home"),
    ).resultsFor("rust");
    expect(found.map((r) => r.id), ["search:rust", "tab:t"]);
    expect(found.last.kind, ResultKind.tab);
  });
}
