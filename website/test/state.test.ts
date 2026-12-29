import assert from "node:assert/strict";
import { test } from "node:test";
import { placesIn, reduce, snapped, start, type Action, type State } from "../src/open/state.ts";
import { spaces, tabOf } from "../src/open/tabs.ts";

const after = (actions: readonly Action[], from: State = start): State =>
  actions.reduce((state, action) => reduce(state, action), from);

await test("every tab of a Space is a tab, and stands in its own Space", () => {
  for (const space of spaces) {
    const all = [...space.pinned, ...space.today, ...space.folders.flatMap((each) => each.tabs)];
    assert.ok(all.every((tab) => tabOf(tab).space === space.id));
  }
});

await test("a tab is pinned, unpinned to the end of Today, archived and brought back", () => {
  const pinned = after([{ kind: "pinned", tab: "chairs" }]);
  assert.deepEqual(placesIn(pinned, "pinned"), ["chairs"]);
  const unpinned = after([{ kind: "unpinned", tab: "chairs" }], pinned);
  assert.equal(placesIn(unpinned, "today").at(-1), "chairs");
  const archived = after([{ kind: "archived", tab: "chairs" }], unpinned);
  assert.deepEqual(placesIn(archived, "archive"), ["chairs"]);
  assert.ok(
    placesIn(after([{ kind: "opened", tab: "chairs" }], archived), "today").includes("chairs"),
  );
});

await test("a rule opens the tab in its Space, and undoing it goes back without the tab", () => {
  const routed = after([{ kind: "routed", tab: "soup", path: "/" }]);
  assert.equal(routed.space, "home");
  assert.equal(placesIn(routed, "today").at(-1), "soup");
  const undone = after([{ kind: "undone" }], routed);
  assert.deepEqual({ ...undone, way: start.way }, start);
});

await test("a split ends when one of its tabs is archived", () => {
  const split = after([
    { kind: "opened", tab: "moon" },
    { kind: "beside", left: "/", right: "/tab/moon" },
  ]);
  assert.equal(split.split?.share, 0.5);
  assert.notEqual(after([{ kind: "archived", tab: "chairs" }], split).split, null);
  assert.equal(after([{ kind: "archived", tab: "moon" }], split).split, null);
});

await test("the divider snaps to the middle and leaves both pages room", () => {
  assert.deepEqual([0.49, 0.6, 0.05, 0.97].map(snapped), [0.5, 0.6, 0.2, 0.8]);
});
