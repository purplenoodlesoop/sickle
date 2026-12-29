import { globalStyle, keyframes, style } from "@vanilla-extract/css";
import { phone, vars } from "../app/theme.css.ts";

const barHeight = "calc(60px + env(safe-area-inset-bottom))";

export const window = style({
  display: "grid",
  gridTemplateColumns: `${vars.size.sidebar} minmax(0, 1fr)`,
  height: "100dvh",
  overflow: "hidden",
  background: `linear-gradient(${vars.colour.frame}, ${vars.colour.frameDeep})`,
  "@media": {
    [phone]: { display: "block", height: "auto", overflow: "visible", background: "none" },
  },
});

export const stage = style({
  position: "relative",
  display: "grid",
  gridTemplateColumns: "minmax(0, 1fr)",
  minHeight: 0,
  margin: "9px 9px 9px 0",
  selectors: {
    '&[data-split="true"]': {
      gridTemplateColumns: "calc(var(--share) * (100% - 9px)) 9px minmax(0, 1fr)",
    },
  },
  "@media": { [phone]: { display: "block", margin: 0 } },
});

const beside = keyframes({ from: { transform: "translateX(40px)", opacity: 0 } });

export const second = style({
  animation: `${beside} 0.24s cubic-bezier(0.2, 0, 0, 1)`,
  "@media": { [phone]: { display: "none" } },
});

export const divider = style({
  cursor: "col-resize",
  touchAction: "none",
  borderRadius: "5px",
  outlineOffset: "-2px",
  ":hover": { background: vars.colour.accent },
  "@media": { [phone]: { display: "none" } },
});

/** Where a dragged tab would go. */
export const dropHere = style({
  position: "absolute",
  inset: "0 0 0 50%",
  borderRadius: "12px",
  opacity: 0,
  pointerEvents: "none",
  background: vars.colour.accent,
  transition: "opacity 0.12s",
  selectors: { '[data-over="true"] > &': { opacity: 0.32 } },
});

export const page = style({
  position: "relative",
  minHeight: 0,
  borderRadius: "12px",
  overflowX: "clip",
  overflowY: "auto",
  overscrollBehavior: "contain",
  outline: "none",
  color: vars.colour.text,
  background: vars.colour.page,
  boxShadow: "0 0 0 1px rgb(0 0 0 / 0.06), 0 2px 14px rgb(0 0 0 / 0.16)",
  containerType: "inline-size",
  "@media": {
    [phone]: {
      minHeight: "100dvh",
      paddingBottom: barHeight,
      borderRadius: 0,
      boxShadow: "none",
      overflowY: "visible",
    },
  },
});

export const skip = style({
  position: "absolute",
  left: "12px",
  top: "-60px",
  zIndex: 50,
  padding: "10px 16px",
  borderRadius: "9px",
  color: vars.colour.onAccent,
  background: vars.colour.accent,
  ":focus": { top: "12px" },
});

export const backdrop = style({
  display: "none",
  "@media": {
    [phone]: {
      display: "block",
      position: "fixed",
      inset: 0,
      zIndex: 25,
      background: "rgb(0 0 0 / 0.3)",
      opacity: 0,
      pointerEvents: "none",
      transition: "opacity 0.3s",
    },
  },
  selectors: {
    '&[data-open="true"]': { "@media": { [phone]: { opacity: 1, pointerEvents: "auto" } } },
  },
});

export const phoneBar = style({
  display: "none",
  "@media": {
    [phone]: {
      position: "fixed",
      insetInline: 0,
      bottom: 0,
      zIndex: 20,
      display: "flex",
      alignItems: "center",
      gap: "6px",
      height: barHeight,
      padding: "8px 10px calc(8px + env(safe-area-inset-bottom))",
      color: vars.colour.ink,
      background: vars.colour.frame,
      boxShadow: "0 -1px 0 rgb(0 0 0 / 0.07), 0 -6px 22px rgb(0 0 0 / 0.1)",
      touchAction: "none",
      userSelect: "none",
    },
  },
});

export const phoneTool = style({
  display: "grid",
  placeItems: "center",
  width: "44px",
  height: "44px",
  borderRadius: "12px",
});

export const phoneAddress = style({
  flex: 1,
  minWidth: 0,
  height: "44px",
  padding: "0 16px",
  borderRadius: "14px",
  fontSize: "15px",
  background: vars.colour.row,
});

globalStyle(`${phoneAddress} span`, {
  display: "block",
  overflow: "hidden",
  textOverflow: "ellipsis",
  whiteSpace: "nowrap",
});

export const phoneSpace = style({ padding: "0 4px 0 8px" });

export const phoneCount = style({
  display: "grid",
  placeItems: "center",
  width: "44px",
  height: "44px",
});

globalStyle(`${phoneCount} b`, {
  display: "grid",
  placeItems: "center",
  minWidth: "25px",
  height: "25px",
  padding: "0 5px",
  border: "2px solid currentColor",
  borderRadius: "8px",
  fontSize: "12.5px",
  fontVariantNumeric: "tabular-nums",
});
