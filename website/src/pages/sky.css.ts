import { globalStyle, style } from "@vanilla-extract/css";
import { vars } from "../app/theme.css.ts";

const star = (x: number, y: number, size: number): string =>
  `radial-gradient(circle at ${x}% ${y}%, white 0 ${size}px, transparent ${size + 0.6}px)`;

export const sky = style({
  position: "absolute",
  inset: 0,
  overflow: "hidden",
  background: `linear-gradient(${vars.colour.skyHigh}, ${vars.colour.skyLow})`,
});

export const stars = style({
  position: "absolute",
  inset: 0,
  opacity: "var(--dark)",
  backgroundImage: [
    star(8, 12, 1),
    star(17, 58, 0.8),
    star(26, 8, 1.3),
    star(34, 30, 0.7),
    star(43, 14, 0.9),
    star(52, 40, 1.1),
    star(58, 6, 0.8),
    star(66, 24, 1.4),
    star(73, 10, 0.8),
    star(81, 34, 1),
    star(88, 15, 1.2),
    star(95, 44, 0.8),
    star(12, 82, 1),
    star(39, 74, 0.8),
  ].join(", "),
});

export const arcs = style({
  position: "absolute",
  right: "5cqw",
  bottom: 0,
  width: "min(60cqw, 900px)",
  overflow: "visible",
  "@container": { "(max-width: 700px)": { width: "86cqw", right: "7cqw" } },
});

globalStyle(`${arcs} > path`, { fill: "none", strokeWidth: 21, strokeLinecap: "round" });
for (const [index, stroke] of [
  vars.colour.arcA,
  vars.colour.arcB,
  vars.colour.arcC,
  vars.colour.arcD,
].entries()) {
  globalStyle(`${arcs} > path:nth-of-type(${index + 1})`, { stroke });
}

export const orbit = style({
  transformOrigin: "200px 200px",
  transform: "rotate(calc(var(--at) * 180deg))",
});

export const sun = style({
  fill: "oklch(0.86 0.15 75)",
  filter: "drop-shadow(0 0 12px oklch(0.86 0.15 75 / 0.8))",
  selectors: { '[data-light="moon"] &': { opacity: 0 } },
});

export const moon = style({
  fill: "oklch(0.96 0.03 95)",
  opacity: 0,
  filter: "drop-shadow(0 0 9px oklch(0.96 0.05 95 / 0.7))",
  selectors: { '[data-light="moon"] &': { opacity: 1 } },
});
