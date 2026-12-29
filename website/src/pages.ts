import type { IconName } from "./shell/Icon.tsx";

/** Where the source is. */
export const repository = "https://github.com/purplenoodlesoop/sickle";

export type SitePage = {
  readonly path: string;
  readonly name: string;
  readonly title: string;
  readonly icon: IconName;
};

/** The pinned tabs of the site. */
export const sitePages: readonly SitePage[] = [
  {
    path: "/",
    name: "Everything in its place",
    title: "Sickle: a browser that keeps your pages in order",
    icon: "arcs",
  },
  {
    path: "/light",
    name: "As light as Safari",
    title: "As light as Safari · Sickle",
    icon: "feather",
  },
  {
    path: "/private",
    name: "Private, no account",
    title: "Private, no account · Sickle",
    icon: "shield",
  },
  {
    path: "/sync",
    name: "On the Mac and Android",
    title: "On the Mac and Android · Sickle",
    icon: "ring",
  },
  { path: "/get", name: "Get Sickle", title: "Get Sickle", icon: "down" },
];

/** The four that are Favorites too, and so are there in every Space. */
export const favorites = sitePages.filter((page) => page.path !== "/get");
