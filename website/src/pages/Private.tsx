import { Next } from "./Next.tsx";
import * as css from "./page.css.ts";

const calls = [
  {
    to: "Google",
    when: "You search, and while you type in the Command Bar, for suggestions",
  },
  { to: "Google Translate", when: "You ask for a page to be translated. It gets the page’s text" },
  { to: "EasyList and EasyPrivacy", when: "Once a day, for new lists of what to block" },
  {
    to: "Chrome Web Store",
    when: "You install an extension from there, and once a day for its updates",
  },
  {
    to: "Sickle’s update service",
    when: "While it’s open, over one connection that tells when there’s a newer Sickle",
  },
  { to: "GitHub", when: "To download that newer Sickle" },
  { to: "Your own server", when: "You’ve linked your devices. Otherwise never" },
] as const;

export const Private = () => (
  <article>
    <header class={css.head}>
      <h1>Nobody to sign in to</h1>
      <p>
        There’s no account, and Sickle doesn’t report on you. Ads and trackers are blocked from the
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
        On a Mac, WebKit itself refuses the request, by the rules of EasyList and EasyPrivacy. You
        can switch it off for one site, pause it everywhere, or add rules of your own. On Android,
        uBlock Origin comes built in.
      </p>
    </section>
    <section class={css.section}>
      <h2>A private Space lives in memory</h2>
      <p class={css.lead}>
        No history, no archive, no icon is written down. Close its window, and it’s gone. Links from
        other apps never land in it.
      </p>
    </section>
    <Next path="/sync">But your phone should know your tabs</Next>
  </article>
);
