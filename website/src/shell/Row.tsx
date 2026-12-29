import type { ComponentChildren } from "preact";
import { pathOfTab } from "../open/state.ts";
import type { Tab } from "../open/tabs.ts";
import { sitePages } from "../pages.ts";
import { nameOf, tabAt } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { Icon, SiteIcon, type IconName } from "./Icon.tsx";
import * as css from "./sidebar.css.ts";

/** The icon of a page of this site, or of an invented one. */
export const PageIcon = ({
  path,
  size = 16,
}: {
  readonly path: string;
  readonly size?: number;
}) => {
  const tab = tabAt(path);
  if (tab !== undefined) {
    return <SiteIcon hue={tab.hue} id={tab.site} size={size} />;
  }
  const icon: IconName = sitePages.find((page) => page.path === path)?.icon ?? "page";
  return <Icon name={icon} size={size} />;
};

const Sign = ({ sign }: { readonly sign: Tab["sign"] }) => {
  if (sign === "playing") {
    return (
      <span aria-label="playing" class={css.playing} role="img">
        <i />
        <i />
        <i />
      </span>
    );
  }
  return sign === "dev" ? <span class={css.dev}>dev</span> : null;
};

export const Row = ({
  path,
  isNested = false,
  children,
}: {
  readonly path: string;
  readonly isNested?: boolean;
  /** The buttons at its end. */
  readonly children?: ComponentChildren;
}) => {
  const { path: shown, isSplit, dispatch } = useBrowser();
  return (
    <div class={css.slot}>
      <a
        aria-current={shown === path && !isSplit ? "page" : undefined}
        class={`${css.row} ${isNested ? css.nested : ""}`}
        href={path}
        onClick={() => {
          dispatch({ kind: "sheet", isOpen: false });
          dispatch({ kind: "archive", isOpen: false });
          if (isSplit) {
            dispatch({ kind: "apart" });
          }
        }}
        onDragStart={(event) => {
          event.dataTransfer?.setData("text/x-sickle", path);
        }}
      >
        <span class={css.mark}>
          <PageIcon path={path} />
        </span>
        <span class={css.name}>{nameOf(path)}</span>
        <Sign sign={tabAt(path)?.sign} />
      </a>
      {children}
    </div>
  );
};

/** A tab that can be put away: one of Today goes to the archive, a pinned one back to Today. */
export const TabRow = ({ tab, isPinned }: { readonly tab: Tab; readonly isPinned: boolean }) => {
  const { path, dispatch, open } = useBrowser();
  return (
    <Row path={pathOfTab(tab.id)}>
      <button
        aria-label={isPinned ? `Unpin ${tab.title}` : `Close ${tab.title}`}
        class={css.close}
        onClick={() => {
          dispatch({ kind: isPinned ? "unpinned" : "archived", tab: tab.id });
          if (!isPinned && path === pathOfTab(tab.id)) {
            open("/");
          }
        }}
        type="button"
      >
        <Icon name="close" size={14} />
      </button>
    </Row>
  );
};

/** Two pages beside each other are one row. */
export const SplitRow = () => {
  const { state, isSplit, dispatch, open } = useBrowser();
  if (state.split === null) {
    return null;
  }
  const { left, right } = state.split;
  return (
    <div class={css.slot}>
      <a aria-current={isSplit ? "page" : undefined} class={css.row} href={left}>
        {[left, right].map((path) => (
          <span class={css.half} key={path}>
            <span class={css.mark}>
              <PageIcon path={path} />
            </span>
            <span class={css.name}>{nameOf(path)}</span>
          </span>
        ))}
      </a>
      <button
        aria-label="Take the two pages apart"
        class={css.close}
        onClick={() => {
          dispatch({ kind: "apart" });
          open(left);
        }}
        type="button"
      >
        <Icon name="close" size={14} />
      </button>
    </div>
  );
};
