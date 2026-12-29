import { globalStyle, keyframes, style } from "@vanilla-extract/css";
import { phone, vars } from "../app/theme.css.ts";

const appear = keyframes({ from: { opacity: 0, transform: "translateY(-6px) scale(0.985)" } });

export const dialog = style({
  position: "fixed",
  inset: 0,
  width: "min(640px, calc(100vw - 24px))",
  maxWidth: "none",
  height: "fit-content",
  maxHeight: "none",
  margin: "28dvh auto 0",
  padding: 0,
  border: 0,
  color: vars.colour.text,
  background: "none",
  overflow: "visible",
  "@media": { [phone]: { marginTop: "calc(12px + env(safe-area-inset-top))" } },
});

globalStyle(`${dialog}::backdrop`, { background: "rgb(0 0 0 / 0.16)" });

export const panel = style({
  borderRadius: "16px",
  overflow: "hidden",
  background: vars.colour.page,
  boxShadow: `0 0 0 1px ${vars.colour.line}, 0 24px 70px rgb(0 0 0 / 0.34)`,
  animation: `${appear} 0.12s ease-out`,
});

export const field = style({
  display: "flex",
  alignItems: "center",
  gap: "12px",
  padding: "0 18px",
  color: vars.colour.textQuiet,
});

globalStyle(`${field} input`, {
  flex: 1,
  minWidth: 0,
  height: "58px",
  border: 0,
  outline: 0,
  background: "none",
  fontSize: "20px",
  color: vars.colour.text,
});
globalStyle(`${field} input::placeholder`, { color: vars.colour.textQuiet, opacity: 1 });

export const hits = style({
  padding: "6px",
  borderTop: `1px solid ${vars.colour.line}`,
  maxHeight: "min(420px, 58dvh)",
  overflowY: "auto",
});

export const hit = style({
  display: "flex",
  alignItems: "center",
  gap: "12px",
  minHeight: "42px",
  padding: "0 12px",
  borderRadius: "10px",
  fontSize: "15px",
  cursor: "pointer",
  color: vars.colour.text,
  selectors: {
    '&[aria-selected="true"]': { background: vars.colour.accent, color: vars.colour.onAccent },
  },
});

globalStyle(`${hit} > span`, {
  flex: 1,
  overflow: "hidden",
  whiteSpace: "nowrap",
  textOverflow: "ellipsis",
});
globalStyle(`${hit} > small`, { fontSize: "12px", opacity: 0.75 });

export const none = style({ margin: 0, padding: "14px 12px", fontSize: "15px" });
