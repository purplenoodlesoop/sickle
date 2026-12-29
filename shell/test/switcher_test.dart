import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/overlay/model/switcher.dart";

TabView _tab(String id, int activated, {bool selected = false}) => TabView(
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
  activatedAtMillis: activated,
);

void main() {
  test("the current tab leads even when a newer tab was opened unselected", () {
    final all = [
      _tab("old", 1),
      _tab("current", 2, selected: true),
      _tab("background", 3),
    ].toIList();
    final opened = Switcher.opened(all, 1);
    expect(opened.tabs.map((t) => t.id), ["current", "background", "old"]);
    expect(opened.chosen?.id, "background");
    expect(opened.stepped(1).chosen?.id, "old");
    expect(opened.stepped(2).chosen?.id, "current");
  });
}
