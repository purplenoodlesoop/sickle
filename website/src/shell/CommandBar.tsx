import { useEffect, useLayoutEffect, useRef, useState } from "preact/hooks";
import { docPages } from "../content.ts";
import { pathOfTab } from "../open/state.ts";
import { spaces, tabs } from "../open/tabs.ts";
import { sitePages } from "../pages.ts";
import { nameOf } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { Icon, type IconName } from "./Icon.tsx";
import * as css from "./command.css.ts";

type Hit = {
  readonly id: string;
  readonly title: string;
  readonly kind: string;
  readonly icon: IconName;
  readonly run: () => void;
};

const useHits = (query: string): readonly Hit[] => {
  const { path, isSplit, open, dispatch, putBeside } = useBrowser();
  const close = () => {
    dispatch({ kind: "bar", isOpen: false });
  };
  const pageHit = (page: string, kind: string, icon: IconName): Hit => ({
    id: page,
    title: nameOf(page),
    kind,
    icon,
    run: () => {
      open(page);
    },
  });
  const all: readonly Hit[] = [
    ...sitePages.map((page) => pageHit(page.path, "Pinned", page.icon)),
    ...spaces.map((space) => ({
      id: `space-${space.id}`,
      title: `Go to ${space.name}`,
      kind: "Space",
      icon: space.icon,
      run: () => {
        close();
        dispatch({ kind: "space", space: space.id });
      },
    })),
    {
      id: "split",
      title: isSplit ? "Take the pages apart" : "Put the moon beside this page",
      kind: "Action",
      icon: "split",
      run: () => {
        close();
        if (isSplit) {
          dispatch({ kind: "apart" });
        } else {
          putBeside(pathOfTab("moon"));
        }
      },
    },
    ...docPages.map((page) => pageHit(page.path, "How to", "page")),
    ...tabs
      .filter((tab) => pathOfTab(tab.id) !== path)
      .map((tab) =>
        pageHit(
          pathOfTab(tab.id),
          spaces.find((space) => space.id === tab.space)?.name ?? "",
          "page",
        ),
      ),
  ];
  const wanted = query.trim().toLowerCase();
  const rank = (hit: Hit): number => {
    const title = hit.title.toLowerCase();
    return title.startsWith(wanted) ? 0 : title.includes(` ${wanted}`) ? 1 : 2;
  };
  return all
    .filter((hit) => hit.title.toLowerCase().includes(wanted))
    .toSorted((one, other) => (wanted === "" ? 0 : rank(one) - rank(other)))
    .slice(0, 9);
};

const Panel = () => {
  const { dispatch } = useBrowser();
  const [query, setQuery] = useState("");
  const [at, setAt] = useState(0);
  const hits = useHits(query);
  const chosen = Math.min(at, hits.length - 1);
  const move = (steps: number) => {
    setAt((chosen + steps + hits.length) % Math.max(1, hits.length));
  };
  const keys: { readonly [key: string]: () => void } = {
    ArrowDown: () => {
      move(1);
    },
    ArrowUp: () => {
      move(-1);
    },
    Enter: () => {
      hits[chosen]?.run();
    },
    Escape: () => {
      dispatch({ kind: "bar", isOpen: false });
    },
  };
  return (
    <div class={css.panel}>
      <label class={css.field}>
        <Icon name="search" size={20} />
        <input
          aria-activedescendant={hits[chosen] === undefined ? undefined : `hit-${chosen}`}
          aria-controls="hits"
          aria-expanded="true"
          aria-label="Go to a page, a tab or a Space"
          autocomplete="off"
          onInput={(event) => {
            setQuery(event.currentTarget.value);
            setAt(0);
          }}
          onKeyDown={(event) => {
            const act = keys[event.key];
            if (act !== undefined && !event.isComposing) {
              event.preventDefault();
              act();
            }
          }}
          placeholder="Where to?"
          role="combobox"
          spellcheck={false}
          type="text"
          value={query}
        />
      </label>
      <div class={css.hits} id="hits" role="listbox">
        {hits.map((hit, index) => (
          <div
            aria-selected={index === chosen}
            class={css.hit}
            id={`hit-${index}`}
            key={hit.id}
            onClick={hit.run}
            onKeyDown={undefined}
            onPointerMove={() => {
              setAt(index);
            }}
            role="option"
            tabIndex={-1}
          >
            <Icon name={hit.icon} size={18} />
            <span>{hit.title}</span>
            <small>{hit.kind}</small>
          </div>
        ))}
        {hits.length === 0 ? (
          <p class={css.none}>
            Nothing here by that name. In Sickle, Enter would search the web for it.
          </p>
        ) : null}
      </div>
    </div>
  );
};

export const CommandBar = () => {
  const { state, dispatch } = useBrowser();
  const dialog = useRef<HTMLDialogElement>(null);
  // Before the next key, which may be typed at once.
  useLayoutEffect(() => {
    if (state.isBarOpen) {
      dialog.current?.showModal();
      dialog.current?.querySelector("input")?.focus();
    } else {
      dialog.current?.close();
    }
  }, [state.isBarOpen]);
  useEffect(() => {
    const listen = (event: KeyboardEvent) => {
      if (event.key.toLowerCase() === "k" && (event.metaKey || event.ctrlKey)) {
        event.preventDefault();
        dispatch({ kind: "bar", isOpen: true });
      }
    };
    globalThis.addEventListener("keydown", listen);
    return () => {
      globalThis.removeEventListener("keydown", listen);
    };
  }, [dispatch]);
  return (
    <dialog
      aria-label="Command Bar"
      class={css.dialog}
      onClick={(event) => {
        if (event.target === dialog.current) {
          dispatch({ kind: "bar", isOpen: false });
        }
      }}
      onCancel={(event) => {
        event.preventDefault();
        dispatch({ kind: "bar", isOpen: false });
      }}
      ref={dialog}
    >
      {state.isBarOpen ? <Panel /> : null}
    </dialog>
  );
};
