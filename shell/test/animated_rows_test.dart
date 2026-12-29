import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/sidebar/widget/animated_rows.dart";

Widget _rows(List<String> keys, {bool animate = true}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 200,
      child: AnimatedRows(
        animate: animate,
        rows: [
          for (final key in keys) (key, SizedBox(height: 32, child: Text(key))),
        ],
      ),
    ),
  ),
);

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(AnimatedRows)).height;

void main() {
  test("a key that left stays after the nearest key before it", () {
    expect(merged(["a", "b", "c", "d"], ["a", "d"]), ["a", "b", "c", "d"]);
    expect(merged(["a", "b", "c"], ["b", "c"]), ["a", "b", "c"]);
    expect(merged(["a", "b"], ["a", "x", "b"]), ["a", "x", "b"]);
    expect(merged(["a", "b", "c"], ["c", "a"]), ["c", "a", "b"]);
  });

  testWidgets("a removed row closes in place and then goes", (tester) async {
    await tester.pumpWidget(_rows(["a", "b", "c"]));
    expect(_height(tester), 96);
    await tester.pumpWidget(_rows(["a", "c"]));
    expect(find.text("b"), findsOneWidget);
    await tester.pump(rowMotion ~/ 2);
    expect(_height(tester), inExclusiveRange(64, 96));
    await tester.pumpAndSettle();
    expect(find.text("b"), findsNothing);
    expect(_height(tester), 64);
  });

  testWidgets("a new row opens from nothing", (tester) async {
    await tester.pumpWidget(_rows(["a"]));
    await tester.pumpWidget(_rows(["a", "b", "c"]));
    expect(_height(tester), 32);
    await tester.pump(rowMotion ~/ 2);
    expect(_height(tester), inExclusiveRange(32, 96));
    await tester.pumpAndSettle();
    expect(_height(tester), 96);
  });

  testWidgets("rows stand at once while a Space fills in", (tester) async {
    await tester.pumpWidget(_rows(["a"], animate: false));
    await tester.pumpWidget(_rows(["a", "b"], animate: false));
    expect(_height(tester), 64);
    await tester.pumpWidget(_rows(["b"], animate: false));
    expect(_height(tester), 32);
  });

  testWidgets("a row keeps its state while it opens and settles", (
    tester,
  ) async {
    final key = GlobalKey();
    Widget build(List<String> keys) => Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedRows(
        animate: true,
        rows: [
          for (final k in keys)
            (k, k == "a" ? SizedBox(key: key, height: 32) : const SizedBox()),
        ],
      ),
    );
    await tester.pumpWidget(build(["a"]));
    final before = key.currentContext;
    await tester.pumpWidget(build(["x", "a"]));
    await tester.pumpAndSettle();
    expect(key.currentContext, same(before));
  });

  testWidgets("a row arriving below the fold scrolls into view", (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget build(int count, {bool animate = true}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 200,
          height: 100,
          child: SingleChildScrollView(
            controller: controller,
            child: AnimatedRows(
              animate: animate,
              revealArrivals: true,
              rows: [
                for (var i = 0; i < count; i++)
                  ("$i", SizedBox(height: 32, child: Text("$i"))),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(build(5, animate: false));
    await tester.pumpWidget(build(6, animate: false));
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
    await tester.pumpWidget(build(7));
    await tester.pumpAndSettle();
    expect(controller.offset, controller.position.maxScrollExtent);
    expect(controller.offset, greaterThan(0));
  });
}
