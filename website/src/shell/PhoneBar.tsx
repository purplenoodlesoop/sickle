import { useRef } from "preact/hooks";
import { pathOfTab, placesIn } from "../open/state.ts";
import { sitePages } from "../pages.ts";
import { useBrowser } from "./browser.tsx";
import { Icon } from "./Icon.tsx";
import { useAddress } from "./Sidebar.tsx";
import * as css from "./window.css.ts";

const pages = sitePages.map((page) => page.path);

/** On Android the sidebar is a bar at the bottom: sideways it goes to the next tab, and up it opens the
 * tabs. */
export const PhoneBar = () => {
  const { state, space, path, open, dispatch } = useBrowser();
  const from = useRef<{ readonly x: number; readonly y: number } | null>(null);
  const address = useAddress();
  // In the order of the sidebar: pinned, then today's.
  const places = [
    ...(space.id === "sickle" ? pages : []),
    ...[...placesIn(state, "pinned"), ...placesIn(state, "today")].map(pathOfTab),
  ];
  const end = (x: number, y: number) => {
    const start = from.current;
    from.current = null;
    if (start === null) {
      return;
    }
    const [right, up] = [x - start.x, start.y - y];
    const next = places[places.indexOf(path) + (right < 0 ? 1 : -1)];
    if (up > 28 && up > Math.abs(right)) {
      dispatch({ kind: "sheet", isOpen: true });
    } else if (Math.abs(right) > 44 && next !== undefined) {
      open(next);
    }
  };
  return (
    <div
      class={css.phoneBar}
      onPointerCancel={() => {
        from.current = null;
      }}
      onPointerDown={(event) => {
        from.current = { x: event.clientX, y: event.clientY };
      }}
      onPointerUp={(event) => {
        end(event.clientX, event.clientY);
      }}
    >
      <button
        aria-label="Reload"
        class={css.phoneTool}
        onClick={() => {
          globalThis.location.reload();
        }}
        type="button"
      >
        <Icon name="reload" size={18} />
      </button>
      <button
        class={css.phoneAddress}
        onClick={() => {
          dispatch({ kind: "bar", isOpen: true });
        }}
        type="button"
      >
        <span>{address}</span>
      </button>
      <span aria-hidden="true" class={css.phoneSpace}>
        <Icon name={space.icon} size={18} />
      </span>
      <button
        aria-controls="sidebar"
        aria-expanded={state.isSheetOpen}
        aria-label={`Show the tabs, ${places.length} are open`}
        class={css.phoneCount}
        onClick={() => {
          dispatch({ kind: "sheet", isOpen: true });
        }}
        type="button"
      >
        <b>{places.length}</b>
      </button>
    </div>
  );
};
