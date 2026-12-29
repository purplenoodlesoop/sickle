import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/widget/extensions_tray.dart";

class _RecordingHost extends SidebarHost {
  final performed = <String>[];
  final sizes = <Size>[];

  @override
  Future<void> extensionAction(
    String id,
    double x,
    double y,
    double width,
    double height,
  ) async {
    performed.add(id);
    sizes.add(Size(width, height));
  }
}

ExtensionView _extension(
  String id, {
  bool enabled = true,
  bool hasAction = true,
  String badge = "",
}) => ExtensionView(
  id: id,
  name: id,
  version: "1.0",
  enabled: enabled,
  hasOptions: false,
  hasAction: hasAction,
  badge: badge,
);

Scope _scope(SidebarHost recorder) => Scope(
  overrides: {host.overrideWith(Store<SidebarHost>.accum((_) => recorder))},
)..read(extensions);

Widget _tray(Scope scope) => Caffeine(
  scopeFactory: (_) => scope,
  child: MaterialApp(
    theme: sidebarTheme(Palette.standard),
    home: const Scaffold(body: ExtensionsTray()),
  ),
);

void main() {
  testWidgets("only enabled extensions with an action show", (tester) async {
    final recorder = _RecordingHost();
    final scope = _scope(recorder)
      ..fire(extensionsRendered, [
        _extension("sponsor", badge: "3"),
        _extension("sleeping", enabled: false),
        _extension("silent", hasAction: false),
      ]);
    await tester.pumpWidget(_tray(scope));
    await tester.pump();
    expect(find.byType(ExtensionButton), findsOneWidget);
    expect(find.text("3"), findsOneWidget);
  });

  testWidgets("a click asks the window to perform the action at the button", (
    tester,
  ) async {
    final recorder = _RecordingHost();
    final scope = _scope(recorder)
      ..fire(extensionsRendered, [_extension("sponsor")]);
    await tester.pumpWidget(_tray(scope));
    await tester.pump();
    await tester.tap(find.byType(ExtensionButton));
    await tester.pump();
    expect(recorder.performed, ["sponsor"]);
    expect(recorder.sizes.single.width, 28);
  });

  testWidgets("the tray takes no space without extensions", (tester) async {
    await tester.pumpWidget(_tray(_scope(_RecordingHost())));
    await tester.pump();
    expect(find.byType(ExtensionButton), findsNothing);
    expect(tester.getSize(find.byType(ExtensionsTray)), Size.zero);
  });
}
