import { spaces, tabOf, type SpaceId } from "./tabs.ts";

/** A tab in the sidebar: where it stands, and in which part. */
export type Place = {
  readonly tab: string;
  readonly space: SpaceId;
  readonly tier: "pinned" | "today" | "archive";
};

/** Two pages beside each other. */
export type Split = {
  readonly left: string;
  readonly right: string;
  /** The part of the width that the left one has. */
  readonly share: number;
};

export type State = {
  readonly space: SpaceId;
  /** Which way the last change of Space went. */
  readonly way: "left" | "right";
  readonly places: readonly Place[];
  readonly split: Split | null;
  readonly peek: string | null;
  readonly little: string | null;
  /** A rule has moved this tab to another Space. */
  readonly moved: { readonly tab: string; readonly from: SpaceId; readonly path: string } | null;
  readonly isArchiveOpen: boolean;
  readonly isBarOpen: boolean;
  /** On a phone the sidebar is a sheet. */
  readonly isSheetOpen: boolean;
};

export type Action =
  | { readonly kind: "space"; readonly space: SpaceId }
  | { readonly kind: "opened" | "pinned" | "unpinned" | "archived"; readonly tab: string }
  | { readonly kind: "peek" | "little"; readonly path: string | null }
  | { readonly kind: "beside"; readonly left: string; readonly right: string }
  | { readonly kind: "share"; readonly share: number }
  | { readonly kind: "apart" }
  | { readonly kind: "routed"; readonly tab: string; readonly path: string }
  | { readonly kind: "undone" | "settled" }
  | { readonly kind: "archive" | "bar" | "sheet"; readonly isOpen: boolean };

export const start: State = {
  space: "sickle",
  way: "right",
  places: spaces.flatMap((space) => [
    ...space.pinned.map((tab) => ({ tab, space: space.id, tier: "pinned" }) as const),
    ...space.today.map((tab) => ({ tab, space: space.id, tier: "today" }) as const),
  ]),
  split: null,
  peek: null,
  little: null,
  moved: null,
  isArchiveOpen: false,
  isBarOpen: false,
  isSheetOpen: false,
};

const isInFolder = (tab: string): boolean =>
  spaces.some((space) => space.folders.some((folder) => folder.tabs.includes(tab)));

/** The tab in this part of its Space, as the last there, or where it is when it's in that part already. */
const placed = (state: State, tab: string, tier: Place["tier"]): readonly Place[] => {
  const before = state.places.find((place) => place.tab === tab);
  if (before?.tier === tier || isInFolder(tab)) {
    return state.places;
  }
  const space = before?.space ?? tabOf(tab).space;
  return [...state.places.filter((place) => place.tab !== tab), { tab, space, tier }];
};

const positionOf = (id: SpaceId): number => spaces.findIndex((space) => space.id === id);

const entered = (state: State, space: SpaceId): Pick<State, "space" | "way"> => ({
  space,
  way: positionOf(space) < positionOf(state.space) ? "left" : "right",
});

/** A divider that comes near the middle goes there. */
export const snapped = (share: number): number =>
  Math.abs(share - 0.5) < 0.025 ? 0.5 : Math.min(0.8, Math.max(0.2, share));

export const pathOfTab = (tab: string): string => `/tab/${tab}`;

export const reduce = (state: State, action: Action): State => {
  switch (action.kind) {
    case "space": {
      return { ...state, ...entered(state, action.space), isArchiveOpen: false };
    }
    case "opened": {
      const isOpen = state.places.some(
        (each) => each.tab === action.tab && each.tier !== "archive",
      );
      return { ...state, places: isOpen ? state.places : placed(state, action.tab, "today") };
    }
    case "pinned": {
      return { ...state, places: placed(state, action.tab, "pinned") };
    }
    case "unpinned": {
      return { ...state, places: placed(state, action.tab, "today") };
    }
    case "archived": {
      const path = pathOfTab(action.tab);
      const isSplit = state.split?.left === path || state.split?.right === path;
      return {
        ...state,
        places: placed(state, action.tab, "archive"),
        split: isSplit ? null : state.split,
      };
    }
    case "peek": {
      return { ...state, peek: action.path };
    }
    case "little": {
      return { ...state, little: action.path, peek: null };
    }
    case "beside": {
      return {
        ...state,
        split: { left: action.left, right: action.right, share: 0.5 },
        peek: null,
        little: null,
      };
    }
    case "share": {
      return state.split === null
        ? state
        : { ...state, split: { ...state.split, share: snapped(action.share) } };
    }
    case "apart": {
      return { ...state, split: null };
    }
    case "routed": {
      const from = state.space;
      return {
        ...state,
        ...entered(state, tabOf(action.tab).space),
        places: placed(state, action.tab, "today"),
        moved: { tab: action.tab, from, path: action.path },
        little: null,
        peek: null,
      };
    }
    case "undone": {
      return state.moved === null
        ? state
        : {
            ...state,
            ...entered(state, state.moved.from),
            places: state.places.filter((place) => place.tab !== state.moved?.tab),
            moved: null,
          };
    }
    case "settled": {
      return { ...state, moved: null };
    }
    case "archive": {
      return { ...state, isArchiveOpen: action.isOpen };
    }
    case "bar": {
      return { ...state, isBarOpen: action.isOpen, isSheetOpen: false, peek: null };
    }
    case "sheet": {
      return { ...state, isSheetOpen: action.isOpen };
    }
  }
};

export const placesIn = (state: State, tier: Place["tier"]): readonly string[] =>
  state.places
    .filter((place) => place.space === state.space && place.tier === tier)
    .map((place) => place.tab);
