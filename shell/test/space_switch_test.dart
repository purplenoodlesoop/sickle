import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_actions.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/core_session.dart";
import "package:shell/core/view_feed.dart";
import "package:shell/sidebar/widget/sidebar_shell.dart";
import "package:shell/update/model/standing.dart";
import "package:sickle_core/sickle_core.dart" as core;

class _Themed extends StatelessWidget {
  const _Themed();

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: sidebarTheme(Palette.of(context.state(paletteSeed))),
    home: const SidebarShell(),
  );
}

void main() {
  testWidgets(
    "a Space named in the prompt opens without breaking the sidebar",
    (tester) async {
      final session = CoreSession(
        const core.NoEngine(),
        phone: false,
        standing: (_) async => const Standing(),
      )..start();
      late final Scope scope;
      final actions = CoreActions(
        session.scope,
        () => session.state.session.activeSpace,
      );
      scope = Scope(
        overrides: {
          corePort.overrideWith(Store<CorePort>.accum((_) => session)),
          host.overrideWith(Store<SidebarHost>.accum((_) => actions)),
        },
      )..read(viewFeed);
      await tester.runAsync(() async {
        await session.scope
            .fire(core.stateLoaded, core.State.initial("home"))
            .settled;
        await actions.openUrl("example.com", true);
        await scope.fire(windowShown, "home").settled;
      });
      await tester.pumpWidget(
        Caffeine(scopeFactory: (_) => scope, child: const _Themed()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip("New Space"));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, "Work");
      await tester.tap(find.text("Create"));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await scope
            .fire(windowShown, session.state.session.activeSpace!)
            .settled;
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(scope.read(spaceView)?.spaceName, "Work");
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
