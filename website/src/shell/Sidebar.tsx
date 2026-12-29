import type { ComponentChildren } from "preact";
import { useEffect, useLayoutEffect, useRef, useState } from "preact/hooks";
import { docPages } from "../content.ts";
import { pathOfTab, placesIn } from "../open/state.ts";
import { spaces, tabOf } from "../open/tabs.ts";
import { favorites, sitePages } from "../pages.ts";
import { tabAt } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { Icon } from "./Icon.tsx";
import { PageIcon, Row, SplitRow, TabRow } from "./Row.tsx";
import * as css from "./sidebar.css.ts";

/** The address of this site, once a browser knows it. */
export const useAddress = (): string => {
  const { path } = useBrowser();
  const [host, setHost] = useState("Sickle");
  useEffect(() => {
    setHost(globalThis.location.host);
  }, []);
  return tabAt(path)?.site ?? host;
};

const Header = () => {
  const { dispatch } = useBrowser();
  const address = useAddress();
  const tools = [
    {
      name: "Back",
      icon: "back",
      run: () => {
        globalThis.history.back();
      },
    },
    {
      name: "Forward",
      icon: "forward",
      run: () => {
        globalThis.history.forward();
      },
    },
    {
      name: "Reload",
      icon: "reload",
      run: () => {
        globalThis.location.reload();
      },
    },
  ] as const;
  return (
    <>
      <div class={css.header}>
        <span aria-hidden="true" class={css.lights}>
          <i />
          <i />
          <i />
        </span>
        {tools.map((tool) => (
          <button
            aria-label={tool.name}
            class={css.tool}
            key={tool.name}
            onClick={() => {
              tool.run();
            }}
            type="button"
          >
            <Icon name={tool.icon} />
          </button>
        ))}
      </div>
      <button
        class={css.address}
        onClick={() => {
          dispatch({ kind: "bar", isOpen: true });
        }}
        title="Open the Command Bar"
        type="button"
      >
        <span class={css.name}>{address}</span>
        <kbd>⌘K</kbd>
      </button>
    </>
  );
};

const Favorites = () => {
  const { path, dispatch } = useBrowser();
  return (
    <nav aria-label="Favorites" class={css.favorites}>
      {favorites.map((page) => (
        <a
          aria-current={page.path === path ? "page" : undefined}
          aria-label={page.name}
          class={css.favorite}
          href={page.path}
          key={page.path}
          onClick={() => {
            dispatch({ kind: "sheet", isOpen: false });
          }}
          title={page.name}
        >
          <Icon name={page.icon} size={20} />
        </a>
      ))}
    </nav>
  );
};

const Folder = ({
  name,
  paths,
  children,
}: {
  readonly name: string;
  readonly paths: readonly string[];
  readonly children: ComponentChildren;
}) => {
  const { path } = useBrowser();
  const [isOpen, setOpen] = useState(false);
  // A folder opens by itself for the tab that is shown.
  const isShown = isOpen || paths.includes(path);
  return (
    <>
      <div class={css.slot}>
        <button
          aria-expanded={isShown}
          class={css.row}
          onClick={() => {
            setOpen(!isShown);
          }}
          type="button"
        >
          <span class={css.mark}>
            <Icon name="folder" />
          </span>
          <span class={css.name}>{name}</span>
          <span class={css.chevron}>
            <Icon name="chevron" size={14} />
          </span>
        </button>
      </div>
      <div class={css.folder} data-open={isShown} inert={!isShown}>
        <div>{children}</div>
      </div>
    </>
  );
};

const Pinned = () => {
  const { state, space } = useBrowser();
  const docs = docPages.map((page) => page.path);
  return (
    <nav aria-label="Pinned">
      {space.id === "sickle" ? (
        <>
          {sitePages.map((page) => (
            <Row key={page.path} path={page.path} />
          ))}
          <Folder name="How to" paths={docs}>
            {docs.map((path) => (
              <Row isNested key={path} path={path} />
            ))}
          </Folder>
        </>
      ) : null}
      {space.folders.map((folder) => (
        <Folder key={folder.name} name={folder.name} paths={folder.tabs.map(pathOfTab)}>
          {folder.tabs.map((tab) => (
            <Row isNested key={tab} path={pathOfTab(tab)} />
          ))}
        </Folder>
      ))}
      {placesIn(state, "pinned").map((tab) => (
        <TabRow isPinned key={tab} tab={tabOf(tab)} />
      ))}
    </nav>
  );
};

const Archive = () => {
  const { state, open, dispatch } = useBrowser();
  const [query, setQuery] = useState("");
  const all = placesIn(state, "archive").map(tabOf);
  const found = all.filter((tab) => tab.title.toLowerCase().includes(query.toLowerCase()));
  return (
    <div class={css.archive}>
      <label class={css.search}>
        <Icon name="search" size={14} />
        <input
          aria-label="Search the archive"
          onInput={(event) => {
            setQuery(event.currentTarget.value);
          }}
          placeholder="Search the archive"
          type="search"
          value={query}
        />
      </label>
      {found.map((tab) => (
        <button
          class={css.row}
          key={tab.id}
          onClick={() => {
            dispatch({ kind: "archive", isOpen: false });
            open(pathOfTab(tab.id));
          }}
          type="button"
        >
          <span class={css.mark}>
            <PageIcon path={pathOfTab(tab.id)} />
          </span>
          <span class={css.name}>{tab.title}</span>
          <span class={css.dev}>restore</span>
        </button>
      ))}
      {found.length === 0 ? (
        <p class={css.empty}>
          {all.length === 0 ? "Close a tab, and it’s in here." : "No tab in here is called that."}
        </p>
      ) : null}
    </div>
  );
};

const Today = () => {
  const { state, space, dispatch } = useBrowser();
  return (
    <>
      <div class={css.caption}>
        <span>{space.name}</span>
        <button
          aria-expanded={state.isArchiveOpen}
          class={css.archived}
          onClick={() => {
            dispatch({ kind: "archive", isOpen: !state.isArchiveOpen });
          }}
          type="button"
        >
          <Icon name="box" size={14} />
          Archive
        </button>
      </div>
      {state.isArchiveOpen ? (
        <Archive />
      ) : (
        <nav aria-label="Today">
          <SplitRow />
          {placesIn(state, "today")
            .filter((tab) => state.split?.right !== pathOfTab(tab))
            .map((tab) => (
              <TabRow isPinned={false} key={tab} tab={tabOf(tab)} />
            ))}
        </nav>
      )}
    </>
  );
};

const Strip = () => {
  const { state, dispatch } = useBrowser();
  return (
    <div aria-label="Spaces" class={css.strip} role="group">
      {spaces.map((space) => (
        <button
          aria-label={space.name}
          aria-pressed={space.id === state.space}
          class={css.spaceButton}
          key={space.id}
          onClick={() => {
            dispatch({ kind: "space", space: space.id });
          }}
          title={space.name}
          type="button"
        >
          <Icon name={space.icon} size={18} />
        </button>
      ))}
    </div>
  );
};

/** One highlight for the whole list, which glides to the row that is selected, and stays on it while the
 * rows around it come and go. */
const useGlide = (changes: readonly unknown[]) => {
  const list = useRef<HTMLDivElement>(null);
  const pill = useRef<HTMLDivElement>(null);
  useLayoutEffect(() => {
    const [box, mark] = [list.current, pill.current];
    if (box === null || mark === null) {
      return undefined;
    }
    box.dataset["glides"] = "true";
    const place = () => {
      const row = box.querySelector<HTMLElement>('[aria-current="page"]');
      mark.style.opacity = row === null ? "0" : "1";
      if (row !== null) {
        const top = row.getBoundingClientRect().top - box.getBoundingClientRect().top;
        mark.style.transform = `translateY(${top + box.scrollTop}px)`;
      }
    };
    place();
    const watch = new ResizeObserver(place);
    for (const child of box.children) {
      watch.observe(child);
    }
    return () => {
      watch.disconnect();
    };
  }, changes);
  return { list, pill };
};

export const Sidebar = () => {
  const { state, path, dispatch } = useBrowser();
  const { list, pill } = useGlide([path, state]);
  return (
    <aside aria-label="Sidebar" class={css.sidebar} data-open={state.isSheetOpen} id="sidebar">
      <button
        aria-label="Close the tabs"
        class={css.handle}
        onClick={() => {
          dispatch({ kind: "sheet", isOpen: false });
        }}
        type="button"
      >
        <i />
      </button>
      <Header />
      <Favorites />
      <div class={css.tiers} ref={list}>
        <div aria-hidden="true" class={css.pill} ref={pill} />
        <div class={css.carousel} data-way={state.way} key={state.space}>
          <Pinned />
          <Today />
        </div>
      </div>
      <Strip />
    </aside>
  );
};
