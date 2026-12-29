import { repository } from "../pages.ts";
import * as css from "./page.css.ts";

const clone = `git clone ${repository}\ncd sickle`;

export const Get = () => (
  <article>
    <header class={css.head}>
      <h1>Build it, and move in</h1>
      <p>
        There’s no download yet. Sickle is free software, and you build it from its source with one
        command. It fetches whatever else it needs.
      </p>
    </header>
    <section class={css.section}>
      <div class={css.ways}>
        <div>
          <h2>For a Mac</h2>
          <p>Apple silicon, macOS 26 or later, Xcode and Nix.</p>
          <pre tabIndex={0}>
            <code>{`${clone}\nnix run .#install`}</code>
          </pre>
          <p class={css.small}>Sickle is in Applications when it’s done.</p>
        </div>
        <div>
          <h2>For Android</h2>
          <p>A phone with Android 10 or later, plugged into a Linux PC with Nix.</p>
          <pre tabIndex={0}>
            <code>{`${clone}\nnix run .#android-run`}</code>
          </pre>
          <p class={css.small}>
            Without Split View, Little windows, Boosts and extensions of your own, which only the
            Mac has so far.
          </p>
        </div>
      </div>
    </section>
    <section class={css.section}>
      <h2>Before you move in</h2>
      <p class={css.lead}>
        It’s young. Passkeys don’t work yet, there’s no password manager, and it won’t import what
        you have in another browser.{" "}
        <a class={css.link} href="/docs/questions">
          The rest of what it doesn’t do
        </a>
      </p>
    </section>
    <footer class={css.footer}>
      <a class={css.link} href={repository}>
        The source
      </a>
      <a class={css.link} href="/docs/building">
        Building it
      </a>
      <a class={css.link} href="/docs/shortcuts">
        Shortcuts
      </a>
      <span>MIT licence</span>
    </footer>
  </article>
);
