import * as css from "./page.css.ts";

export const NotFound = () => (
  <article class={css.tabPage}>
    <h1>There’s no page here</h1>
    <p>It may have been archived. That would be like us.</p>
    <a class={css.button} href="/">
      Go to the first tab
    </a>
  </article>
);
