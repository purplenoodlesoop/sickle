import { createContext, type ComponentChildren } from "preact";
import { useContext, useEffect, useMemo, useReducer } from "preact/hooks";
import { useLocation } from "preact-iso";
import { pathOfTab, reduce, start, type Action, type State } from "../open/state.ts";
import { spaces, tabOf, type Space } from "../open/tabs.ts";
import { pathOf, tabAt } from "../places.ts";

type Browser = {
  readonly state: State;
  readonly space: Space;
  /** The page that the address shows. */
  readonly path: string;
  /** Whether the split is what the window shows. */
  readonly isSplit: boolean;
  readonly dispatch: (action: Action) => void;
  /** Goes to a page, and leaves whatever lies over this one. */
  readonly open: (path: string) => void;
  /** Puts a page beside the one that is shown. */
  readonly putBeside: (path: string) => void;
  /** Opens a tab in the Space that a rule names. */
  readonly routed: (tab: string) => void;
  readonly undoRoute: () => void;
};

const Context = createContext<Browser | null>(null);

export const useBrowser = (): Browser => {
  const browser = useContext(Context);
  if (browser === null) {
    throw new Error("outside of the browser");
  }
  return browser;
};

/** The colours and the light of a Space, which the whole window has. */
const useTheme = (space: Space): void => {
  useEffect(() => {
    const { style, dataset } = document.documentElement;
    style.setProperty("--hue", String(space.hue));
    style.setProperty("--at", String(space.light));
    style.setProperty("--dark", space.isDark ? "100%" : "0%");
    dataset["light"] = space.isDark ? "moon" : "sun";
  }, [space]);
};

export const BrowserProvider = ({ children }: { readonly children: ComponentChildren }) => {
  const { path: url, route } = useLocation();
  const path = pathOf(url);
  const tab = tabAt(path)?.id;
  const [state, dispatch] = useReducer(reduce, start);
  const space = spaces.find((each) => each.id === state.space);
  if (space === undefined) {
    throw new Error("a browser has a Space");
  }
  useTheme(space);

  useEffect(() => {
    if (tab !== undefined) {
      dispatch({ kind: "opened", tab });
      dispatch({ kind: "space", space: tabOf(tab).space });
    }
  }, [tab]);

  const browser = useMemo((): Browser => {
    const open = (to: string) => {
      dispatch({ kind: "bar", isOpen: false });
      route(to);
    };
    return {
      state,
      space,
      path,
      isSplit: state.split?.left === path,
      dispatch,
      open,
      putBeside: (right) => {
        const beside = tabAt(right)?.id;
        if (beside !== undefined) {
          dispatch({ kind: "opened", tab: beside });
        }
        dispatch({ kind: "beside", left: path, right });
      },
      routed: (moved) => {
        dispatch({ kind: "routed", tab: moved, path });
        route(pathOfTab(moved));
      },
      undoRoute: () => {
        const back = state.moved?.path ?? "/";
        dispatch({ kind: "undone" });
        route(back);
      },
    };
  }, [state, space, path, route]);

  return <Context.Provider value={browser}>{children}</Context.Provider>;
};
