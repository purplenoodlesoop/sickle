import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/core/core_actions.dart";
import "package:shell/core/core_session.dart";
import "package:shell/update/model/standing.dart";
import "package:sickle_core/sickle_core.dart" as core;

void main() {
  late CoreSession session;
  late CoreActions actions;

  setUp(() async {
    session = CoreSession(
      const core.NoEngine(),
      phone: false,
      standing: (_) async => const Standing(),
    )..start();
    actions = CoreActions(session.scope, () => "home");
    await session.scope
        .fire(core.stateLoaded, core.State.initial("home"))
        .settled;
  });

  tearDown(() => session.stop());

  String only(Iterable<core.Tab> tabs) => tabs.single.id;

  test("an address typed opens a selected tab in the shown Space", () async {
    await actions.openUrl("example.com", true);
    final space = session.state.space("home")!;
    expect(space.todayTabs.single.url, "https://example.com");
    expect(space.selected, space.todayTabs.single.id);
  });

  test("a tab pinned into a new folder lands inside it", () async {
    await actions.openUrl("example.com", true);
    final tab = only(session.state.space("home")!.todayTabs);
    await actions.createFolder("Reading", null, 0);
    final folder = session.state.space("home")!.pinned.single;
    final id = (folder as core.FolderItem).folder.id;
    await actions.moveTab(tab, TierKind.pinned, id, 0);
    final moved = session.state.space("home")!.pinned.single as core.FolderItem;
    expect(moved.folder.items.single, isA<core.TabItem>());
  });

  test("closing a tab archives it", () async {
    await actions.openUrl("example.com", true);
    final tab = only(session.state.space("home")!.todayTabs);
    await actions.closeTab(tab);
    expect(session.state.tab(tab), isNull);
    expect(session.state.archive.single.tab.id, tab);
  });

  test("a new Space becomes the active one", () async {
    await actions.createSpace("Work");
    expect(
      session.state.space(session.state.session.activeSpace!)?.name,
      "Work",
    );
  });

  test("a theme edited in settings becomes the Space's theme", () async {
    await actions.setTheme(
      ThemeEdit(
        base: "#FF3B30",
        gradient: true,
        intensity: 0.8,
        tint: 0.9,
        vibrance: 0.9,
        contrast: false,
        grain: 0,
        appearance: "light",
      ),
    );
    final theme = session.state.space("home")!.theme!;
    expect(theme.base, "#FF3B30");
    expect(theme.appearance, core.ThemeAppearance.light);
    await actions.resetTheme();
    expect(session.state.space("home")!.theme, isNull);
  });
}
