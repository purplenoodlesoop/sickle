import type { ComponentChildren } from "preact";
import { pathOfTab } from "../open/state.ts";
import { spaces, tabOf } from "../open/tabs.ts";
import { repository } from "../pages.ts";
import { useBrowser } from "../shell/browser.tsx";
import { Icon, type IconName } from "../shell/Icon.tsx";
import { Next } from "./Next.tsx";
import * as css from "./page.css.ts";
import { Sky } from "./Sky.tsx";

const moon = pathOfTab("moon");
const soup = tabOf("soup");

/** A link that does what Sickle does with one like it. Without a script it leads to its page. */
const Try = ({
  path,
  isMain = false,
  isOnPhones = true,
  onUse,
  children,
}: {
  readonly path: string;
  readonly isMain?: boolean;
  readonly isOnPhones?: boolean;
  readonly onUse: () => void;
  readonly children: ComponentChildren;
}) => (
  <a
    class={`${isMain ? css.button : css.quietButton} ${isOnPhones ? "" : css.desk}`}
    href={path}
    onClick={(event) => {
      if (!event.metaKey && !event.ctrlKey && !event.shiftKey) {
        event.preventDefault();
        event.stopPropagation();
        onUse();
      }
    }}
  >
    {children}
  </a>
);

const Beside = ({ isMain = false }: { readonly isMain?: boolean }) => {
  const { isSplit, dispatch, putBeside } = useBrowser();
  return (
    <Try
      isMain={isMain}
      isOnPhones={false}
      onUse={() => {
        if (isSplit) {
          dispatch({ kind: "apart" });
        } else {
          putBeside(moon);
        }
      }}
      path={moon}
    >
      {isSplit ? "Take them apart" : "Put it beside this page"}
    </Try>
  );
};

const Hero = () => {
  const { state, dispatch } = useBrowser();
  const at = spaces.findIndex((space) => space.id === state.space);
  const next = spaces[(at + 1) % spaces.length];
  return (
    <header class={css.hero}>
      <Sky />
      <div class={css.heroText}>
        <h1>Everything you have open, in its place</h1>
        <p>
          Sickle is a browser with a sidebar that sorts your pages: the few you always need, those a
          project needs, and whatever today brings.
        </p>
        <div class={css.act}>
          <a class={css.button} href="/get">
            <Icon name="down" size={20} />
            Get Sickle
          </a>
          <a class={css.quietButton} href={repository}>
            <Icon name="code" size={20} />
            The source on GitHub
          </a>
        </div>
        <p>This page works the way Sickle does. Try it.</p>
        <div class={css.act}>
          <Try
            onUse={() => {
              dispatch({ kind: "peek", path: moon });
            }}
            path={moon}
          >
            Peek at a link
          </Try>
          <Beside />
          {next === undefined ? null : (
            <button
              class={css.quietButton}
              onClick={() => {
                dispatch({ kind: "space", space: next.id });
              }}
              type="button"
            >
              Go to {next.name}
            </button>
          )}
        </div>
      </div>
    </header>
  );
};

const tiers: readonly { readonly name: string; readonly icon: IconName; readonly text: string }[] =
  [
    {
      name: "Favorites",
      icon: "arcs",
      text: "The few you open every day, as icons at the top. They’re the same in every Space.",
    },
    {
      name: "Pinned",
      icon: "pin",
      text: "What a project needs, in folders if you like. Wander off, and one click brings the tab back to the page you pinned.",
    },
    {
      name: "Today",
      icon: "page",
      text: "Everything else. After a day it moves to the archive, where you find it again. Or never, if you’d rather.",
    },
  ];

const Spaces = () => {
  const { state, dispatch } = useBrowser();
  return (
    <div class={css.spaces}>
      {spaces.map((space) => (
        <button
          aria-pressed={state.space === space.id}
          class={css.spaceCard}
          data-dark={space.isDark}
          key={space.id}
          onClick={() => {
            dispatch({ kind: "space", space: space.id });
          }}
          style={{ "--own": String(space.hue) }}
          type="button"
        >
          <Icon name={space.icon} size={26} />
          <span>{space.name}</span>
        </button>
      ))}
    </div>
  );
};

const Links = () => {
  const { dispatch, routed } = useBrowser();
  return (
    <div class={css.links}>
      <div>
        <h3>From a pinned tab: Peek</h3>
        <p>
          The page opens over the one you’re reading. Close it and you’re back, or keep it as a tab.
        </p>
        <Try
          onUse={() => {
            dispatch({ kind: "peek", path: moon });
          }}
          path={moon}
        >
          almanac.example/moon
        </Try>
      </div>
      <div class={css.desk}>
        <h3>From another app: a Little window</h3>
        <p>One page and nothing else, over whatever you were doing. Your tabs don’t notice.</p>
        <div class={css.message}>
          <small>Ida</small>
          Soup tonight?{" "}
          <a
            href={pathOfTab(soup.id)}
            onClick={(event) => {
              event.preventDefault();
              event.stopPropagation();
              dispatch({ kind: "little", path: pathOfTab(soup.id) });
            }}
          >
            recipes.example/lentil-soup
          </a>
        </div>
      </div>
      <div>
        <h3>By a rule: into its Space</h3>
        <p>You say which site belongs where. The link goes there by itself, and can be undone.</p>
        <p class={css.rule}>
          <code>recipes.example</code>
          <Icon name="forward" size={14} />
          <span>
            <Icon name="leaf" size={14} /> At home
          </span>
        </p>
        <Try
          onUse={() => {
            routed(soup.id);
          }}
          path={pathOfTab(soup.id)}
        >
          recipes.example/lentil-soup
        </Try>
      </div>
    </div>
  );
};

const Bar = () => {
  const { dispatch } = useBrowser();
  return (
    <button
      class={css.bar}
      onClick={() => {
        dispatch({ kind: "bar", isOpen: true });
      }}
      type="button"
    >
      <Icon name="search" size={22} />
      Where to?
    </button>
  );
};

/** The first page: what Sickle does with pages, to be done here. */
export const Order = () => (
  <article>
    <Hero />
    <section class={css.section}>
      <h2>Swipe, and you’re somewhere else</h2>
      <p class={css.lead}>
        A Space has its own pinned tabs, its own Today and its own colours, and the whole window
        takes them on. Work stays at work.
      </p>
      <Spaces />
    </section>
    <section class={css.section}>
      <h2>Three places for a tab</h2>
      <div class={css.tiers}>
        {tiers.map((tier) => (
          <div key={tier.name}>
            <Icon name={tier.icon} size={28} />
            <h3>{tier.name}</h3>
            <p>{tier.text}</p>
          </div>
        ))}
      </div>
    </section>
    <section class={css.section}>
      <h2>A link knows where to go</h2>
      <Links />
    </section>
    <section class={`${css.section} ${css.desk}`}>
      <h2>Side by side, as one tab</h2>
      <p class={css.lead}>
        Two to four pages share the window and one row in the sidebar. Pull the line between them,
        or drag a tab from the sidebar onto this page.
      </p>
      <Beside isMain />
    </section>
    <section class={css.section}>
      <h2>One bar for everything</h2>
      <p class={css.lead}>
        The Command Bar opens addresses, searches the web, finds any tab in any Space, and does
        whatever Sickle can do.
      </p>
      <Bar />
    </section>
    <Next path="/light">Isn’t all that heavy?</Next>
  </article>
);
