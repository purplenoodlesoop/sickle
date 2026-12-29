import "package:caffeine/caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";

TabView _tab(String id, {bool selected = false}) => TabView(
  id: id,
  url: "https://$id.example/",
  title: id,
  live: true,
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

TiersView _view(List<TabView> today, {List<ItemView> pinned = const []}) =>
    TiersView(
      spaceId: "s1",
      favorites: [],
      pinned: pinned,
      today: [
        for (final (index, tab) in today.indexed)
          ItemView(tab: tab, depth: 0, index: index),
      ],
    );

ItemView _split(String id, List<TabView> panes) => ItemView(
  splitId: id,
  splitLayout: "row",
  splitPanes: panes,
  splitSelected: false,
  depth: 0,
  index: 0,
);

void main() {
  test("a pressed tab is selected until the host confirms it", () async {
    final scope = Scope()
      ..read(selectedId)
      ..fire(tiersRendered, _view([_tab("a", selected: true), _tab("b")]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(selectedId), "a");

    scope.fire(selectPressed, "b");
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(selectedId), "b");

    scope.fire(tiersRendered, _view([_tab("a", selected: true), _tab("b")]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(selectedId), "b");

    scope.fire(tiersRendered, _view([_tab("a"), _tab("b", selected: true)]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(pendingSelection), isNull);
    expect(scope.read(selectedId), "b");
  });

  test("a closed tab leaves the lists until the host drops it", () async {
    final scope = Scope()
      ..read(today)
      ..fire(tiersRendered, _view([_tab("a", selected: true), _tab("b")]));
    await Future<void>.delayed(Duration.zero);

    scope.fire(closePressed, "b");
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(today).map((i) => i.tab?.id), ["a"]);

    scope.fire(tiersRendered, _view([_tab("a", selected: true), _tab("b")]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(today).map((i) => i.tab?.id), ["a"]);

    scope.fire(tiersRendered, _view([_tab("a", selected: true)]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(closing), isEmpty);
    expect(scope.read(today).map((i) => i.tab?.id), ["a"]);
  });

  test("a refused selection is dropped when the slice lacks the tab", () async {
    final scope = Scope()
      ..read(selectedId)
      ..fire(tiersRendered, _view([_tab("a", selected: true), _tab("b")]));
    await Future<void>.delayed(Duration.zero);
    scope.fire(selectPressed, "b");
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(selectedId), "b");
    scope.fire(tiersRendered, _view([_tab("a", selected: true)]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(pendingSelection), isNull);
    expect(scope.read(selectedId), "a");
  });

  test("a closing split hides until the host drops it", () async {
    final split = _split("sp", [_tab("x"), _tab("y")]);
    final scope = Scope()
      ..read(pinned)
      ..fire(
        tiersRendered,
        _view([_tab("a", selected: true)], pinned: [split]),
      );
    await Future<void>.delayed(Duration.zero);
    scope.fire(closePressed, "sp");
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(pinned), isEmpty);
    scope.fire(tiersRendered, _view([_tab("a", selected: true)]));
    await Future<void>.delayed(Duration.zero);
    expect(scope.read(closing), isEmpty);
  });
}
