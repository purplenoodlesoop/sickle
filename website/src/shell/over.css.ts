import { globalStyle, keyframes, style } from "@vanilla-extract/css";
import { phone, vars } from "../app/theme.css.ts";

const grow = keyframes({ from: { opacity: 0, transform: "scale(0.96)" } });
const growFromCorner = keyframes({ from: { opacity: 0, transform: "scale(0.94)" } });
const rise = keyframes({ from: { transform: "translateY(60%)" } });
const drop = keyframes({ from: { opacity: 0, transform: "translateY(-10px)" } });

export const desk = style({ "@media": { [phone]: { display: "none" } } });

export const peek = style({
  width: "min(860px, calc(100vw - 28px))",
  maxWidth: "none",
  height: "min(80dvh, 820px)",
  maxHeight: "none",
  margin: "auto",
  padding: 0,
  border: 0,
  borderRadius: "16px",
  color: vars.colour.text,
  background: vars.colour.page,
  boxShadow: `0 0 0 1px ${vars.colour.line}, 0 30px 90px rgb(0 0 0 / 0.42)`,
  containerType: "inline-size",
  "@media": {
    [phone]: { width: "100%", height: "58dvh", margin: "auto 0 0", borderRadius: "20px 20px 0 0" },
  },
  selectors: {
    "&[open]": { animation: `${grow} 0.12s ease-out` },
    "&::backdrop": { background: "rgb(0 0 0 / 0.34)" },
  },
});

globalStyle(`${peek}[open]`, {
  "@media": { [phone]: { animation: `${rise} 0.26s cubic-bezier(0.2, 0, 0, 1)` } },
});

export const tools = style({
  position: "sticky",
  top: 0,
  zIndex: 1,
  display: "flex",
  alignItems: "center",
  gap: "8px",
  padding: "10px 12px",
  background: vars.colour.page,
  borderBottom: `1px solid ${vars.colour.line}`,
});

globalStyle(`${tools} button`, {
  display: "grid",
  placeItems: "center",
  minWidth: "40px",
  height: "36px",
  padding: "0 12px",
  borderRadius: "9px",
  fontSize: "15px",
  fontWeight: 600,
  background: vars.colour.raised,
});
globalStyle(`${tools} ${desk}`, { "@media": { [phone]: { display: "none" } } });

export const last = style({ marginLeft: "auto" });

export const site = style({
  flex: 1,
  minWidth: 0,
  paddingLeft: "6px",
  fontSize: "14px",
  color: vars.colour.textQuiet,
  overflow: "hidden",
  textOverflow: "ellipsis",
  whiteSpace: "nowrap",
});

export const little = style({
  position: "fixed",
  zIndex: 40,
  right: "44px",
  bottom: "44px",
  width: "440px",
  height: "min(520px, 74dvh)",
  overflowY: "auto",
  borderRadius: "14px",
  color: vars.colour.text,
  background: vars.colour.page,
  boxShadow: `0 0 0 1px ${vars.colour.line}, 0 26px 80px rgb(0 0 0 / 0.45)`,
  containerType: "inline-size",
  transformOrigin: "0 0",
  animation: `${growFromCorner} 0.12s ease-out`,
});

export const toasts = style({
  position: "fixed",
  zIndex: 45,
  top: "26px",
  right: "28px",
  "@media": { [phone]: { top: "14px", right: "14px" } },
});

export const toast = style({
  display: "flex",
  alignItems: "center",
  gap: "14px",
  padding: "8px 8px 8px 18px",
  borderRadius: "12px",
  fontSize: "15px",
  color: vars.colour.text,
  background: vars.colour.page,
  boxShadow: `0 0 0 1px ${vars.colour.line}, 0 10px 34px rgb(0 0 0 / 0.26)`,
  animation: `${drop} 0.18s ease-out`,
});

globalStyle(`${toast} button`, {
  height: "34px",
  padding: "0 14px",
  borderRadius: "8px",
  fontWeight: 600,
  color: vars.colour.onAccent,
  background: vars.colour.accent,
});
