import "package:caffeine/caffeine.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/model/hover.dart";
import "package:shell/sidebar/store/hover.dart";

class _Host extends SidebarHost {
  @override
  Future<void> hoverTab(String? id, double top) async {}
}

Scope _scope() => Scope(
  overrides: {host.overrideWith(Store<SidebarHost>.accum((_) => _Host()))},
)..read(hoveredTabId);

Future<String?> _settled(Scope scope) async {
  await pumpEventQueue();
  return scope.read(hoveredTabId);
}

void main() {
  test(
    "the row under the pointer gets its button back when a scroll stops",
    () async {
      final scope = _scope()..fire(hoverChanged, const Hover("a", 0));
      expect(await _settled(scope), "a");
      scope
        ..fire(sidebarScrolled, true)
        ..fire(hoverLeft, "a")
        ..fire(hoverChanged, const Hover("b", 40));
      expect(await _settled(scope), isNull);
      scope.fire(sidebarScrolled, false);
      expect(await _settled(scope), "b");
    },
  );

  test(
    "a late exit from the row just left keeps the row just entered",
    () async {
      final scope = _scope()
        ..fire(hoverChanged, const Hover("a", 0))
        ..fire(hoverChanged, const Hover("b", 40))
        ..fire(hoverLeft, "a");
      expect(await _settled(scope), "b");
      scope.fire(hoverLeft, "b");
      expect(await _settled(scope), isNull);
    },
  );
}
