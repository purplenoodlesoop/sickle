import { downloads, repository } from "../pages.ts";
import { Icon } from "../shell/Icon.tsx";
import * as css from "./page.css.ts";

const clone = `git clone ${repository}\ncd sickle`;

export const Get = () => (
  <article>
    <header class={css.head}>
      <h1>Take it, and move in</h1>
      <p>Sickle is free, and so is its source. Nobody asks for your name.</p>
    </header>
    <section class={css.section}>
      <div class={css.ways}>
        <div>
          <h2>For a Mac</h2>
          <a class={css.button} href={downloads.mac}>
            <Icon name="down" size={20} />
            Download for the Mac
          </a>
          <p>
            Apple silicon, macOS 26 or later. Open the archive and drag Sickle into Applications.
          </p>
        </div>
        <div>
          <h2>For Android</h2>
          <a class={css.button} href={downloads.android}>
            <Icon name="down" size={20} />
            Download for Android
          </a>
          <p>
            Android 10 or later. Open the file on the phone, and Android asks whether the app you
            got it with may install others.
          </p>
          <p class={css.small}>
            Split View, Little windows, Boosts, and extensions of your own are only on the Mac so
            far.
          </p>
        </div>
      </div>
    </section>
    <section class={css.section}>
      <h2>It keeps itself up to date</h2>
      <p class={css.lead}>
        A newer Sickle appears as one line at the bottom of the sidebar. Click it, and your windows
        and tabs are back a moment later. When nobody’s at the Mac, Sickle updates itself, but never
        while something downloads or plays, or while a private window is open. It installs only
        what’s signed with the two keys it knows.
      </p>
    </section>
    <section class={css.section}>
      <h2>Or build it yourself</h2>
      <p class={css.lead}>
        One command fetches whatever else it needs. Your own build gets no updates.
      </p>
      <div class={css.ways}>
        <div>
          <h3>On a Mac</h3>
          <p>With Xcode and Nix.</p>
          <pre tabIndex={0}>
            <code>{`${clone}\nnix run .#install`}</code>
          </pre>
          <p class={css.small}>Sickle is in Applications when it’s done.</p>
        </div>
        <div>
          <h3>For Android</h3>
          <p>With the phone plugged into a Linux PC that has Nix.</p>
          <pre tabIndex={0}>
            <code>{`${clone}\nnix run .#android-run`}</code>
          </pre>
        </div>
      </div>
    </section>
    <section class={css.section}>
      <h2>Before you move in</h2>
      <p class={css.lead}>
        It’s young. Passkeys don’t work yet, it keeps no passwords itself, and it won’t import what
        you have in another browser.{" "}
        <a class={css.link} href="/docs/questions">
          The rest of what it doesn’t do
        </a>
      </p>
    </section>
    <footer class={css.footer}>
      <a class={css.link} href={repository}>
        The source on GitHub
      </a>
      <a class={css.link} href="/docs/building">
        Building it
      </a>
      <a class={css.link} href="/docs/shortcuts">
        Shortcuts
      </a>
      <span>MIT license</span>
    </footer>
  </article>
);
