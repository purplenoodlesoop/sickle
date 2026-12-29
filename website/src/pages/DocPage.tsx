import { docPages } from "../content.ts";
import * as css from "./page.css.ts";

export const DocPage = ({ at, isAlone }: { readonly at: number; readonly isAlone: boolean }) => {
  const next = isAlone ? docPages[at + 1] : undefined;
  return (
    <article class={css.docs}>
      <div class={css.prose} dangerouslySetInnerHTML={{ __html: docPages[at]?.html ?? "" }} />
      {next === undefined ? null : (
        <a class={css.link} href={next.path}>
          Next: {next.title}
        </a>
      )}
    </article>
  );
};
