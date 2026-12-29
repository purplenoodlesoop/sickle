import { Next } from "./Next.tsx";
import * as css from "./page.css.ts";

/** From measurements/2026-10-24.json. */
const measured = {
  page: {
    title: "One page open in each",
    rows: [
      { what: "Memory", unit: "MB", sickle: 231, safari: 645.4 },
      { what: "From launch to usable", unit: "s", sickle: 0.87, safari: 1.41 },
      { what: "Processor when idle", unit: "%", sickle: 0.17, safari: 0.07 },
    ],
  },
  session: {
    title: "A sidebar of five tabs, and the same five in Safari",
    rows: [
      { what: "Memory", unit: "MB", sickle: 592, safari: 2622.7 },
      { what: "From launch to usable", unit: "s", sickle: 0.87, safari: 1.43 },
      { what: "Processor when idle", unit: "%", sickle: 0.45, safari: 3.95 },
    ],
  },
} as const;

type Row = {
  readonly what: string;
  readonly unit: string;
  readonly sickle: number;
  readonly safari: number;
};

const shown = (value: number, unit: string): string =>
  unit === "MB" ? `${Math.round(value).toLocaleString("en")} MB` : `${value} ${unit}`;

const Bars = ({ title, rows }: { readonly title: string; readonly rows: readonly Row[] }) => (
  <table class={css.bars}>
    <caption>{title}</caption>
    <thead>
      <tr>
        <th scope="col">Less is better</th>
        <th scope="col">Sickle</th>
        <th scope="col">Safari</th>
      </tr>
    </thead>
    <tbody>
      {rows.map(({ what, unit, sickle, safari }) => {
        const most = Math.max(sickle, safari);
        return (
          <tr key={what}>
            <th scope="row">{what}</th>
            <td data-who="Sickle" style={{ "--part": sickle / most }}>
              {shown(sickle, unit)}
            </td>
            <td data-who="Safari" style={{ "--part": safari / most }}>
              {shown(safari, unit)}
            </td>
          </tr>
        );
      })}
    </tbody>
  </table>
);

export const Light = () => (
  <article>
    <header class={css.head}>
      <h1>Safari’s engine, a different place to live</h1>
      <p>
        On a Mac, pages are drawn by the WebKit that’s already there, so sites look and behave as
        they do in Safari, and macOS keeps the engine up to date. Sickle is only what’s around it.
      </p>
    </header>
    <section class={css.section}>
      <Bars rows={measured.page.rows} title={measured.page.title} />
      <Bars rows={measured.session.rows} title={measured.session.title} />
      <p class={css.small}>
        Measured once, on 24 October 2026, with an early build on an Apple M1 Pro and macOS 26.3.
        Launch is until Sickle has drawn its sidebar, and until Safari has a window. Power wasn’t
        measured. <code>nix run .#measure</code> does the same on your Mac.
      </p>
    </section>
    <section class={css.section}>
      <h2>A tab you’ve left alone goes to sleep</h2>
      <p class={css.lead}>
        That’s where the difference comes from. Safari had all five pages open. Sickle has the one
        you’re looking at, and wakes another when you click it: the same address, the same place on
        the page, the same way back.
      </p>
      <dl class={css.facts}>
        <div>
          <dt>Today</dt>
          <dd>asleep after 2 hours, and after half an hour on battery</dd>
        </div>
        <div>
          <dt>Pinned</dt>
          <dd>asleep after 12 hours</dd>
        </div>
        <div>
          <dt>Favorites, and whatever plays or holds a form you haven’t sent</dt>
          <dd>awake</dd>
        </div>
      </dl>
    </section>
    <Next path="/private">And what does it know about you?</Next>
  </article>
);
