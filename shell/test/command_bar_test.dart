import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/command_bar/model/command_bar.dart";

void main() {
  CommandResult result(String id) =>
      CommandResult(id: id, kind: ResultKind.url, title: id);

  group("CommandBar", () {
    test("moving wraps around the results", () {
      final bar = const CommandBar(
        open: true,
        query: "a",
      ).found([result("1"), result("2"), result("3")].toIList());
      expect(bar.moved(-1).selected, 2);
      expect(bar.moved(1).moved(1).moved(1).selected, 0);
    });

    test("typing resets the selection and keeps results until found", () {
      final bar = const CommandBar(
        open: true,
        query: "",
      ).found([result("1"), result("2")].toIList()).moved(1);
      final typed = bar.typed("ab");
      expect(typed.query, "ab");
      expect(typed.selected, 0);
      expect(typed.results.length, 2);
    });

    test("typing makes the old results stale so Enter opens the text", () {
      final bar = const CommandBar(
        open: true,
        query: "",
      ).found([result("1")].toIList());
      expect(bar.chosen?.id, "1");
      final typed = bar.typed("ab");
      expect(typed.chosen, isNull);
      expect(typed.found([result("2")].toIList()).chosen?.id, "2");
    });

    test("suggestions stay while typing until the next ones replace them", () {
      final shown = const CommandBar(
        open: true,
        query: "ru",
      ).searched.suggested(const IListConst(["rust", "ruby"]));
      final typing = shown.typed("rus").searched;
      expect(typing.results.map((r) => r.title), ["rust", "ruby"]);
      final next = typing.suggested(const IListConst(["rust book"]));
      expect(next.results.map((r) => r.title), ["rust book"]);
      expect(next.typed("").searched.results, isEmpty);
    });

    test("chosen is null without results and clamped otherwise", () {
      const empty = CommandBar(open: true, query: "x");
      expect(empty.chosen, isNull);
      final one = empty.found([result("only")].toIList()).copyWith(selected: 7);
      expect(one.chosen?.id, "only");
    });
  });
}
