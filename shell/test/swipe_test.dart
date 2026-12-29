import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/sidebar/model/swipe.dart";

SpaceSummary _space(String id) =>
    SpaceSummary(id: id, name: id, icon: "circle", open: true, archived: false);

final _order = [_space("a"), _space("b"), _space("c")].toIList();
final _tiers = TiersView(spaceId: "s", favorites: [], pinned: [], today: []);

void main() {
  test("a horizontal pan drags, a vertical one scrolls", () {
    final shown = SpaceSwipe.idle.shown("a", leaving: null, order: _order);
    expect(
      shown.moved(const Offset(-12, 2)).phase,
      const SwipePhase.dragging(-12),
    );
    expect(shown.moved(const Offset(1, 9)).phase, const SwipePhase.scrolling());
  });

  test("a committed drag settles towards the next Space, then waits", () {
    final until = DateTime(2026);
    final dragged = SpaceSwipe.idle
        .shown("a", leaving: null, order: _order)
        .moved(const Offset(-100, 0));
    final committed = dragged.committed("b", leaving: _tiers, until: until);
    expect(
      committed.phase,
      SwipePhase.settling(
        from: -100,
        towards: -1,
        enteringId: "b",
        leaving: _tiers,
      ),
    );
    expect(committed.settled().phase, const SwipePhase.waiting("b"));
    expect(
      committed.settled().shown("b", leaving: _tiers, order: _order).phase,
      const SwipePhase.idle(),
    );
    expect(committed.coolingAt(DateTime(2025)), isTrue);
    expect(committed.coolingAt(DateTime(2027)), isFalse);
  });

  test("a Space arriving while idle slides in from its side", () {
    final shown = SpaceSwipe.idle
        .shown("b", leaving: null, order: _order)
        .shown("a", leaving: _tiers, order: _order);
    expect(
      shown.phase,
      SwipePhase.settling(
        from: 0,
        towards: 1,
        enteringId: "a",
        leaving: _tiers,
      ),
    );
    expect(shown.settled().phase, const SwipePhase.idle());
  });

  test("neighbours wrap around the live Spaces", () {
    expect(_order.neighbour("c", 1), "a");
    expect(_order.neighbour("a", -1), "c");
    expect(_order.neighbour("zz", 1), isNull);
  });
}
