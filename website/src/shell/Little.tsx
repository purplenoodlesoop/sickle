import { useEffect, useRef } from "preact/hooks";
import { PageAt } from "../pages/PageAt.tsx";
import { nameOf, tabAt } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { Icon } from "./Icon.tsx";
import * as css from "./over.css.ts";

/** A small window with one page, over everything. */
export const Little = () => {
  const { state, dispatch, open, routed } = useBrowser();
  const opened = useRef<HTMLButtonElement>(null);
  const { little } = state;
  useEffect(() => {
    if (little !== null) {
      opened.current?.focus({ preventScroll: true });
    }
  }, [little]);
  if (little === null) {
    return null;
  }
  const tab = tabAt(little);
  const close = () => {
    dispatch({ kind: "little", path: null });
  };
  return (
    <div
      aria-label={`Little window: ${nameOf(little)}`}
      class={css.little}
      onKeyDown={(event) => {
        if (event.key === "Escape") {
          close();
        }
      }}
      role="dialog"
    >
      <div class={css.tools}>
        <span class={css.site}>{tab?.site}</span>
        <button
          onClick={() => {
            close();
            // The rule for recipes is the only one there is.
            if (tab?.site === "recipes.example") {
              routed(tab.id);
            } else {
              open(little);
            }
          }}
          ref={opened}
          type="button"
        >
          Open in Sickle
        </button>
        <button aria-label="Close" onClick={close} type="button">
          <Icon name="close" size={18} />
        </button>
      </div>
      <PageAt isAlone={false} path={little} />
    </div>
  );
};
