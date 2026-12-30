import { Next } from "./Next.tsx";
import * as css from "./page.css.ts";

const calls = [
  {
    to: "Google",
    when: "When you search, or as you type in the Command Bar for suggestions",
  },
  { to: "Google Translate", when: "When you ask to translate a page; it gets the page’s text" },
  { to: "EasyList and EasyPrivacy", when: "Once a day, for new lists of what to block" },
  {
    to: "Chrome Web Store",
    when: "When you add an extension from there, and once a day for updates",
  },
  {
    to: "Sickle’s update service",
    when: "While open, over one connection that says when there’s a newer Sickle",
  },
  { to: "GitHub", when: "To download that newer Sickle" },
  { to: "Your own server", when: "If you link your devices; otherwise never" },
] as const;

export const Private = () => (
  <article>
    <header class={css.head}>
      <h1>Nobody to sign in to</h1>
      <p>
        There’s no account, and Sickle doesn’t report on you. It blocks ads and trackers from the
        first launch.
      </p>
    </header>
    <section class={css.section}>
      <h2>Everyone Sickle talks to</h2>
      <p class={css.lead}>
        Besides the sites you open, this is the whole list on a Mac. Extensions you add make calls
        of their own.
      </p>
      <dl class={css.facts}>
        {calls.map((call) => (
          <div key={call.to}>
            <dt>{call.to}</dt>
            <dd>{call.when}</dd>
          </div>
        ))}
      </dl>
    </section>
    <section class={css.section}>
      <h2>Blocked before it’s asked for</h2>
      <p class={css.lead}>
        On a Mac, WebKit itself refuses the request using EasyList and EasyPrivacy rules. You can
        turn blocking off for one site, pause it everywhere, or add your own rules. On Android,
        uBlock Origin comes built in.
      </p>
    </section>
    <section class={css.section}>
      <h2>A private Space lives in memory</h2>
      <p class={css.lead}>
        No history, archive, or icon is saved to disk; close its window and it’s gone. Links from
        other apps never land in it.
      </p>
    </section>
    <Next path="/sync">But your phone should have your tabs</Next>
  </article>
);
