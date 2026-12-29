import type { Tab } from "../open/tabs.ts";
import { useBrowser } from "../shell/browser.tsx";
import { SiteIcon } from "../shell/Icon.tsx";
import * as css from "./page.css.ts";

const Buttons = ({ tab }: { readonly tab: Tab }) => {
  const { state, dispatch } = useBrowser();
  const tier = state.places.find((place) => place.tab === tab.id)?.tier;
  if (tier === undefined) {
    return null;
  }
  const isPinned = tier === "pinned";
  return (
    <div class={css.act}>
      <button
        class={css.button}
        onClick={() => {
          dispatch({ kind: isPinned ? "unpinned" : "pinned", tab: tab.id });
        }}
        type="button"
      >
        {isPinned ? "Unpin it" : "Pin it"}
      </button>
    </div>
  );
};

/** A page of an invented site. */
export const TabPage = ({ tab, isAlone }: { readonly tab: Tab; readonly isAlone: boolean }) => (
  <article class={css.tabPage}>
    <p class={css.site}>
      <SiteIcon hue={tab.hue} id={tab.site} size={26} />
      {tab.site}
    </p>
    <h1>{tab.title}</h1>
    {tab.says.map((text) => (
      <p key={text}>{text}</p>
    ))}
    {isAlone ? <Buttons tab={tab} /> : null}
  </article>
);
