import { docPages } from "./content.ts";
import { pathOfTab } from "./open/state.ts";
import { tabs, type Tab } from "./open/tabs.ts";
import { sitePages } from "./pages.ts";

export const pathOf = (url: string): string => {
  const trimmed = url.replace(/[?#].*$/u, "").replace(/\/$/u, "");
  return trimmed === "" ? "/" : trimmed;
};

export const tabAt = (path: string): Tab | undefined =>
  tabs.find((tab) => pathOfTab(tab.id) === path);

/** What the sidebar calls the page. */
export const nameOf = (path: string): string =>
  sitePages.find((page) => page.path === path)?.name ??
  docPages.find((page) => page.path === path)?.title ??
  tabAt(path)?.title ??
  "No such page";

export const titleOf = (path: string): string =>
  sitePages.find((page) => page.path === path)?.title ?? `${nameOf(path)} · Sickle`;
