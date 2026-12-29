import { globalStyle } from "@vanilla-extract/css";
import { phone, still, vars } from "./theme.css.ts";

globalStyle("*, *::before, *::after", { boxSizing: "border-box" });

globalStyle("html", { height: "100%", WebkitTextSizeAdjust: "100%" });

globalStyle('html[data-covered="true"]', {
  "@media": { [phone]: { overflow: "hidden", overscrollBehavior: "none" } },
});

globalStyle(":root", {
  colorScheme: "light dark",
  transition:
    "--hue 0.45s cubic-bezier(0.3, 0, 0.2, 1), --dark 0.45s linear, --at 0.9s cubic-bezier(0.3, 0, 0.2, 1)",
  "@media": { [still]: { transition: "none" } },
});

globalStyle("body", {
  margin: 0,
  minHeight: "100%",
  color: vars.colour.ink,
  background: vars.colour.frame,
  fontFamily: vars.font.system,
  fontSize: "13px",
  lineHeight: 1.4,
  WebkitFontSmoothing: "antialiased",
  "@media": { [phone]: { background: vars.colour.page } },
});

globalStyle("button, input", { font: "inherit", color: "inherit" });

globalStyle("button", { cursor: "pointer", border: 0, background: "none", padding: 0 });

globalStyle("a", { color: "inherit", textDecoration: "none" });

globalStyle("svg", { display: "block" });

globalStyle(":focus-visible", {
  outline: `2.5px solid ${vars.colour.accent}`,
  outlineOffset: "2px",
});

globalStyle("::selection", { background: vars.colour.accent, color: vars.colour.onAccent });

globalStyle("*, *::before, *::after", {
  "@media": {
    [still]: {
      animation: "none !important",
      transition: "none !important",
      scrollBehavior: "auto",
    },
  },
});
