import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/store/swipe.dart";
import "package:shell/sidebar/widget/sidebar_pane.dart";

class _RecordingHost extends SidebarHost {
  final selected = <String>[];

  @override
  Future<void> selectTab(String id) async => selected.add(id);
}

TabView _tab(
  String id,
  String title, {
  bool selected = false,
  bool live = true,
}) => TabView(
  id: id,
  url: "https://$id.example/",
  title: title,
  live: live,
  loading: false,
  selected: selected,
  hasHome: false,
  awayFromHome: false,
  localhost: false,
  audible: false,
  muted: false,
  hasVideo: false,
  autoplayAllowed: false,
  pictureInPicture: true,
  blocking: true,
  canGoBack: false,
  canGoForward: false,
  translated: false,
  activatedAtMillis: 0,
);

SpaceView _space() => SpaceView(
  spaceId: "s1",
  spaceName: "Personal",
  spaceIcon: "sparkles",
  archiveAfter: "day",
  peek: "pinned",
  themeBase: "#9B8CFF",
  themeCustom: false,
  themeGradient: false,
  themeIntensity: 0.5,
  themeTint: 0.5,
  themeVibrance: 0.5,
  themeContrast: false,
  themeGrain: 0,
  themeAppearance: "dark",
  themeBackground: "#2C293D",
  themeBackgroundEnd: "#2C293D",
  isPrivate: false,
  externalLinks: "littleWindow",
  rulesWithinSpace: false,
  blockingPaused: false,
  folders: [],
  sidebarWidth: 260,
);

TiersView _tiers() => TiersView(
  spaceId: "s1",
  favorites: [_tab("fav", "DuckDuckGo")],
  pinned: [
    ItemView(
      folderId: "f1",
      folderName: "Reading",
      folderCollapsed: false,
      depth: 0,
      index: 0,
    ),
    ItemView(
      tab: _tab("nix", "Nixpkgs manual"),
      parentFolderId: "f1",
      depth: 1,
      index: 0,
    ),
  ],
  today: [
    ItemView(
      tab: _tab("wiki", "Sickle - Wikipedia", selected: true),
      depth: 0,
      index: 0,
    ),
    ItemView(tab: _tab("old", "Sleeping", live: false), depth: 0, index: 1),
  ],
);

TiersView _long() => TiersView(
  spaceId: "s1",
  favorites: [],
  pinned: [],
  today: [
    for (var i = 0; i < 40; i++)
      ItemView(
        tab: _tab("t$i", "Tab $i", selected: i == 0),
        depth: 0,
        index: i,
      ),
  ],
);

List<SpaceSummary> _spaces() => [
  SpaceSummary(
    id: "s1",
    name: "Personal",
    icon: "sparkles",
    open: true,
    archived: false,
  ),
  SpaceSummary(
    id: "s2",
    name: "Work",
    icon: "work",
    open: false,
    archived: false,
  ),
];

void main() {
  testWidgets("the pane renders tiers and reports a tap as a selection", (
    tester,
  ) async {
    final recorder = _RecordingHost();
    final scope =
        Scope(
            overrides: {
              host.overrideWith(Store<SidebarHost>.accum((_) => recorder)),
            },
          )
          ..read(spaceView)
          ..read(tiers)
          ..read(spaces)
          ..fire(spaceRendered, _space())
          ..fire(tiersRendered, _tiers())
          ..fire(spacesRendered, _spaces());
    await tester.pumpWidget(
      Caffeine(
        scopeFactory: (_) => scope,
        child: MaterialApp(
          theme: sidebarTheme(Palette.standard),
          home: const Scaffold(
            body: SizedBox(width: 260, child: SidebarPane()),
          ),
        ),
      ),
    );
    await tester.pump();
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text("PERSONAL"), findsOneWidget);
    expect(find.text("Reading"), findsOneWidget);
    expect(find.text("Nixpkgs manual"), findsOneWidget);
    expect(find.text("Sickle - Wikipedia"), findsOneWidget);
    expect(find.text("New tab"), findsOneWidget);

    await tester.tap(find.text("Sleeping"));
    await tester.pump(const Duration(milliseconds: 400));
    expect(recorder.selected, ["old"]);
  });

  testWidgets(
    "a small sideways swipe that springs back keeps the list's scroll",
    (tester) async {
      final scope =
          Scope(
              overrides: {
                host.overrideWith(
                  Store<SidebarHost>.accum((_) => _RecordingHost()),
                ),
              },
            )
            ..read(spaceView)
            ..read(tiers)
            ..read(spaces)
            ..read(swipe)
            ..fire(spaceRendered, _space())
            ..fire(tiersRendered, _long())
            ..fire(spacesRendered, _spaces());
      await tester.pumpWidget(
        Caffeine(
          scopeFactory: (_) => scope,
          child: MaterialApp(
            theme: sidebarTheme(Palette.standard),
            home: const Scaffold(
              body: SizedBox(width: 260, height: 500, child: SidebarPane()),
            ),
          ),
        ),
      );
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      ScrollPosition list() => tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .map((s) => s.position)
          .firstWhere((p) => p.axis == Axis.vertical && p.maxScrollExtent > 0);
      list().jumpTo(300);
      await tester.pump();

      scope
        ..fire(panStarted, null)
        ..fire(panMoved, const Offset(24, 0));
      await tester.pump(const Duration(milliseconds: 16));
      scope.fire(panEnded, tester.getSize(find.byType(SidebarPane)).width);
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(list().pixels, 300);
    },
  );
}
