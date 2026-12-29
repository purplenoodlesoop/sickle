import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/core/sidebar_views.dart";
import "package:sickle_core/sickle_core.dart" as core;

import "support/core_fixture.dart";

void main() {
  final folder = core.Item.folder(
    core.Folder(
      id: "f",
      name: "Reading",
      collapsed: true,
      items: IList([
        core.Item.tab(Fixture.tab("asleep")),
        core.Item.tab(Fixture.tab("awake")),
      ]),
    ),
  );
  final state = Fixture.home(
    pinned: IList([folder]),
    today: IList([core.Item.tab(Fixture.tab("t", "https://music.example/"))]),
    selected: "t",
  );
  const facts = core.NativeFacts(
    pages: IMapConst({
      "awake": core.PageFacts(),
      "t": core.PageFacts(audible: true, mediaTitle: "Song", canGoBack: true),
    }),
    playing: IListConst(["t"]),
  );

  test("a collapsed folder shows only its loaded tabs", () {
    final pinned = SidebarViews(state, facts).of("home")!.tiers.pinned;
    expect(pinned.map((r) => r.folderId ?? r.tab?.id), ["f", "awake"]);
    expect(pinned.last.depth, 1);
    expect(pinned.last.parentFolderId, "f");
  });

  test("a tab carries what its page reports", () {
    final slices = SidebarViews(state, facts).of("home")!;
    final row = slices.tiers.today.single.tab!;
    expect(row.live, isTrue);
    expect(row.selected, isTrue);
    expect(row.audible, isTrue);
    expect(row.mediaTitle, "Song");
    expect(row.canGoBack, isTrue);
    expect(slices.tiers.selected?.id, "t");
    expect(slices.playing.map((t) => t.id), ["t"]);
  });

  test("a tab with no page is asleep", () {
    final row = SidebarViews(
      state,
      core.NativeFacts.none,
    ).of("home")!.tiers.today.single.tab!;
    expect(row.live, isFalse);
    expect(row.audible, isFalse);
  });

  test("the Space list and folder choices come from the core", () {
    final slices = SidebarViews(state, facts).of("home")!;
    expect(slices.spaces.map((s) => (s.name, s.open)), [
      ("Personal", true),
      ("Work", false),
    ]);
    expect(slices.space.folders.map((f) => f.name), ["Reading"]);
  });

  test("the window's theme is painted as the Mac app paints it", () {
    final vivid = Fixture.home(
      theme: const core.SpaceTheme(
        base: "#FF3B30",
        gradient: true,
        intensity: 0.8,
        tint: 0.9,
        vibrance: 0.9,
      ),
    );
    final space = SidebarViews(vivid, facts).of("home")!.space;
    expect(space.themeBackground, "#B32E27");
    expect(space.themeBackgroundEnd, "#DE1409");
  });

  test("an unknown Space has no slices", () {
    expect(SidebarViews(state, facts).of("gone"), isNull);
  });
}
