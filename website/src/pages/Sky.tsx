import * as css from "./sky.css.ts";

/** The sky of the Space: the four arcs of Sickle's mark, and over them its light. The moon is a sickle,
 * of course. */
export const Sky = () => (
  <div aria-hidden="true" class={css.sky}>
    <div class={css.stars} />
    <svg class={css.arcs} viewBox="0 0 400 212">
      <g class={css.orbit}>
        <circle class={css.sun} cx="-14" cy="200" r="15" />
        <path class={css.moon} d="M-7 185.5a16 16 0 1 0 0 29a13 13 0 1 1 0-29Z" />
      </g>
      <path d="M20 200a180 180 0 0 1 360 0" />
      <path d="M47 200a153 153 0 0 1 306 0" />
      <path d="M74 200a126 126 0 0 1 252 0" />
      <path d="M101 200a99 99 0 0 1 198 0" />
    </svg>
  </div>
);
