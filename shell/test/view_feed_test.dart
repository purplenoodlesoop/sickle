import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/core/core_port.dart";
import "package:shell/core/view_feed.dart";
import "package:sickle_core/sickle_core.dart" as core;

import "support/core_fixture.dart";

void main() {
  test("a window renders its Space, then only what the core changed", () async {
    final port = FixedCore(
      Fixture.home(today: IList([core.Item.tab(Fixture.tab("a"))])),
    );
    final scope = Scope(
      overrides: {corePort.overrideWith(Store<CorePort>.accum((_) => port))},
    );
    final spaces = <SpaceView>[];
    final tiers = <TiersView>[];
    scope
      ..listen(spaceRendered, spaces.add)
      ..listen(tiersRendered, tiers.add)
      ..read(viewFeed);
    await scope.fire(windowShown, "home").settled;
    expect(spaces.map((s) => s.spaceId), ["home"]);
    expect(tiers.single.today.single.tab?.id, "a");
    expect(scope.read(spaceView)?.spaceId, "home");
    expect(scope.read(archive), isEmpty);

    port.change(
      port.state,
      const core.NativeFacts(pages: IMapConst({"a": core.PageFacts()})),
    );
    await pumpEventQueue();
    expect(spaces, hasLength(1));
    expect(tiers.last.today.single.tab?.live, isTrue);

    await scope.fire(windowShown, "work").settled;
    expect(spaces.last.spaceName, "Work");
    expect(tiers.last.today, isEmpty);
    expect(scope.read(spaceView)?.spaceName, "Work");
  });
}
