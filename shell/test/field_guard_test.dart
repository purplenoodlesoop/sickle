import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/field_guard.dart";
import "package:shell/bridge/sidebar.g.dart";

ShortcutView _pin() => ShortcutView(
  action: "pinTab",
  key: "d",
  command: true,
  option: false,
  shift: false,
  control: false,
);

ShortcutView _newTab() => ShortcutView(
  action: "newTab",
  key: "t",
  command: true,
  option: false,
  shift: false,
  control: false,
);

void main() {
  testWidgets("a focused field swallows row shortcuts and keeps the rest", (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: FieldGuard(
          bindings: [_pin(), _newTab()],
          child: Scaffold(
            body: TextField(controller: controller, autofocus: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyT), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyT);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  });

  testWidgets("without a focused field nothing is swallowed", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FieldGuard(
          bindings: [_pin()],
          child: const Scaffold(body: SizedBox()),
        ),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  });
}
