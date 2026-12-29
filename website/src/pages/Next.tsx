import type { ComponentChildren } from "preact";
import { sitePages } from "../pages.ts";
import { Icon } from "../shell/Icon.tsx";
import * as css from "./page.css.ts";

/** The way on, at the end of a page. */
export const Next = ({
  path,
  children,
}: {
  readonly path: string;
  readonly children: ComponentChildren;
}) => (
  <a class={css.next} href={path}>
    <span>
      <small>{children}</small>
      {sitePages.find((page) => page.path === path)?.name}
    </span>
    <Icon name="forward" size={30} />
  </a>
);
