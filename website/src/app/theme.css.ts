import { createGlobalTheme, createGlobalVar, globalStyle } from "@vanilla-extract/css";

export const phone = "(max-width: 760px)";

export const still = "(prefers-reduced-motion: reduce)";

createGlobalVar("hue", { syntax: "<number>", inherits: true, initialValue: "292" });
createGlobalVar("dark", { syntax: "<percentage>", inherits: true, initialValue: "0%" });
createGlobalVar("at", { syntax: "<number>", inherits: true, initialValue: "0.8" });

/** `--hue` is the Space's, `--dark` whether its theme is a dark one, `--at` where the light stands over the
 * page, and `--always` whether the system is dark. */
globalStyle(":root", {
  vars: { "--hue": "292", "--dark": "0%", "--always": "0%", "--at": "0.8" },
  "@media": { "(prefers-color-scheme: dark)": { vars: { "--always": "100%" } } },
});

const shade = "max(var(--dark), var(--always))";

/** The Space's colour, by day and by night. */
const tone = (day: readonly [number, number], night: readonly [number, number]): string =>
  `color-mix(in oklab, oklch(${day[0]} ${day[1]} var(--hue)), oklch(${night[0]} ${night[1]} var(--hue)) ${shade})`;

export const vars = createGlobalTheme(":root", {
  colour: {
    frame: tone([0.885, 0.062], [0.285, 0.068]),
    frameDeep: tone([0.8, 0.098], [0.2, 0.06]),
    ink: tone([0.25, 0.075], [0.94, 0.02]),
    quiet: tone([0.4, 0.075], [0.84, 0.04]),
    row: tone([0.83, 0.075], [0.35, 0.075]),
    rowOn: tone([0.985, 0.012], [0.44, 0.09]),
    page: tone([0.993, 0.004], [0.185, 0.034]),
    raised: tone([0.965, 0.016], [0.24, 0.045]),
    line: tone([0.89, 0.03], [0.33, 0.05]),
    text: tone([0.28, 0.035], [0.93, 0.015]),
    textQuiet: tone([0.45, 0.04], [0.77, 0.03]),
    accent: tone([0.5, 0.19], [0.8, 0.12]),
    onAccent: tone([0.99, 0.01], [0.2, 0.06]),
    skyHigh: tone([0.93, 0.045], [0.16, 0.06]),
    skyLow: tone([0.985, 0.012], [0.3, 0.1]),
    arcA: tone([0.9, 0.06], [0.42, 0.11]),
    arcB: tone([0.82, 0.1], [0.5, 0.15]),
    arcC: tone([0.71, 0.15], [0.59, 0.18]),
    arcD: tone([0.55, 0.22], [0.7, 0.17]),
  },
  font: {
    system:
      '-apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", system-ui, "Roboto", sans-serif',
    display: '"Gabarito Variable", -apple-system, system-ui, sans-serif',
    code: 'ui-monospace, "SF Mono", "Cascadia Code", "Roboto Mono", monospace',
  },
  size: {
    sidebar: "272px",
    row: "32px",
    gap: "3px",
  },
});
