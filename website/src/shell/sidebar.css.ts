import { globalStyle, keyframes, style } from "@vanilla-extract/css";
import { phone, vars } from "../app/theme.css.ts";

const quick = "cubic-bezier(0.2, 0, 0, 1)";

export const sidebar = style({
  position: "relative",
  display: "flex",
  flexDirection: "column",
  minHeight: 0,
  padding: "13px 9px 8px",
  color: vars.colour.ink,
  "@media": {
    [phone]: {
      position: "fixed",
      insetInline: 0,
      bottom: 0,
      zIndex: 30,
      height: "min(82dvh, 680px)",
      padding: "0 12px calc(8px + env(safe-area-inset-bottom))",
      borderRadius: "20px 20px 0 0",
      background: `linear-gradient(${vars.colour.frame}, ${vars.colour.frameDeep})`,
      // The second one goes on below the edge, where a browser's own bar lets the page shine through.
      boxShadow: `0 -8px 40px rgb(0 0 0 / 0.28), 0 50dvh 0 ${vars.colour.frameDeep}`,
      transform: "translateY(105%)",
      visibility: "hidden",
      transition: `transform 0.38s ${quick}, visibility 0s 0.38s`,
      overflow: "hidden",
    },
  },
  selectors: {
    '&[data-open="true"]': {
      "@media": {
        [phone]: {
          transform: "none",
          visibility: "visible",
          transition: `transform 0.38s ${quick}`,
        },
      },
    },
  },
});

export const handle = style({
  display: "none",
  "@media": {
    [phone]: { display: "grid", placeItems: "center", height: "26px", width: "100%", flex: "none" },
  },
});

globalStyle(`${handle} i`, {
  width: "38px",
  height: "5px",
  borderRadius: "3px",
  background: vars.colour.quiet,
  opacity: 0.45,
});

export const header = style({
  display: "flex",
  alignItems: "center",
  gap: "2px",
  padding: "0 2px 9px 7px",
  "@media": { [phone]: { display: "none" } },
});

export const lights = style({ display: "flex", gap: "8px", marginRight: "auto" });

globalStyle(`${lights} i`, {
  width: "12px",
  height: "12px",
  borderRadius: "50%",
  background: vars.colour.quiet,
  opacity: 0.35,
});

export const tool = style({
  display: "grid",
  placeItems: "center",
  width: "28px",
  height: "28px",
  borderRadius: "7px",
  color: vars.colour.quiet,
  ":hover": { background: vars.colour.row, color: vars.colour.ink },
});

export const address = style({
  display: "flex",
  alignItems: "center",
  gap: "8px",
  flex: "none",
  height: "34px",
  padding: "0 7px 0 12px",
  marginBottom: "8px",
  borderRadius: "9px",
  textAlign: "left",
  background: vars.colour.row,
  ":hover": { background: vars.colour.rowOn },
});

globalStyle(`${address} kbd`, {
  padding: "2px 6px",
  borderRadius: "5px",
  fontFamily: "inherit",
  fontSize: "11px",
  color: vars.colour.quiet,
  "@media": { "(hover: none)": { display: "none" } },
});

export const favorites = style({
  display: "grid",
  gridTemplateColumns: "repeat(4, 1fr)",
  gap: "6px",
  marginBottom: "10px",
  flex: "none",
});

export const favorite = style({
  display: "grid",
  placeItems: "center",
  height: "44px",
  borderRadius: "10px",
  color: vars.colour.quiet,
  background: vars.colour.row,
  transition: `background 0.15s, transform 0.15s ${quick}`,
  ":hover": { background: vars.colour.rowOn, color: vars.colour.ink },
  ":active": { transform: "scale(0.96)" },
  selectors: {
    '&[aria-current="page"]': {
      background: vars.colour.rowOn,
      color: vars.colour.accent,
      boxShadow: "0 1px 2px rgb(0 0 0 / 0.14)",
    },
  },
});

export const tiers = style({
  position: "relative",
  flex: 1,
  minHeight: 0,
  overflowY: "auto",
  overflowX: "clip",
  overscrollBehavior: "contain",
  scrollbarWidth: "none",
  marginInline: "-2px",
  paddingInline: "2px",
});

const appear = keyframes({ from: { height: 0, opacity: 0 } });

/** A row that comes grows from nothing in its own place. */
export const slot = style({
  position: "relative",
  height: "35px",
  animation: `${appear} 0.14s ${quick}`,
});

export const pill = style({
  position: "absolute",
  insetInline: "2px",
  top: 0,
  height: vars.size.row,
  borderRadius: "8px",
  background: vars.colour.rowOn,
  boxShadow: "0 1px 2px rgb(0 0 0 / 0.14)",
  opacity: 0,
  transition: `transform 0.24s ${quick}, opacity 0.12s`,
});

export const row = style({
  position: "relative",
  display: "flex",
  alignItems: "center",
  gap: "9px",
  width: "100%",
  height: vars.size.row,
  padding: "0 9px",
  borderRadius: "8px",
  textAlign: "left",
  "@media": { "(hover: hover)": { ":hover": { background: vars.colour.row } } },
  selectors: {
    '&[aria-current="page"]': { background: vars.colour.rowOn },
    '[data-glides="true"] &[aria-current="page"]': { background: "none" },
  },
});

export const nested = style({ paddingLeft: "27px" });

export const mark = style({ flex: "none", width: "16px", height: "16px" });

export const name = style({
  flex: 1,
  minWidth: 0,
  overflow: "hidden",
  whiteSpace: "nowrap",
  textOverflow: "ellipsis",
});

export const dev = style({
  flex: "none",
  padding: "1px 5px",
  borderRadius: "5px",
  fontSize: "10.5px",
  fontWeight: 600,
  color: vars.colour.quiet,
  background: vars.colour.row,
  selectors: { [`${slot}:hover &, ${slot}:focus-within &`]: { opacity: 0 } },
});

const beat = keyframes({ "0%, 100%": { scale: "1 0.3" }, "50%": { scale: "1 1" } });

export const playing = style({
  display: "flex",
  gap: "2px",
  height: "11px",
  alignItems: "flex-end",
  selectors: { [`${slot}:hover &, ${slot}:focus-within &`]: { opacity: 0 } },
});

globalStyle(`${playing} i`, {
  width: "2.5px",
  height: "100%",
  borderRadius: "2px",
  background: vars.colour.accent,
  transformOrigin: "bottom",
  animation: `${beat} 0.9s ease-in-out infinite`,
});
globalStyle(`${playing} i:nth-child(2)`, { animationDelay: "-0.35s" });
globalStyle(`${playing} i:nth-child(3)`, { animationDelay: "-0.6s" });

export const close = style({
  position: "absolute",
  right: "5px",
  top: "4px",
  display: "grid",
  placeItems: "center",
  width: "24px",
  height: "24px",
  borderRadius: "6px",
  color: vars.colour.quiet,
  opacity: 0,
  ":hover": { background: vars.colour.frameDeep, color: vars.colour.ink },
  selectors: {
    [`${slot}:hover &, &:focus-visible`]: { opacity: 1 },
  },
  "@media": { "(hover: none)": { display: "none" } },
});

export const chevron = style({
  color: vars.colour.quiet,
  transition: "rotate 0.15s",
  selectors: { '[aria-expanded="true"] &': { rotate: "90deg" } },
});

export const folder = style({
  display: "grid",
  gridTemplateRows: "0fr",
  transition: `grid-template-rows 0.14s ${quick}`,
  selectors: { '&[data-open="true"]': { gridTemplateRows: "1fr" } },
});

globalStyle(`${folder} > div`, { overflow: "hidden", minHeight: 0 });

export const caption = style({
  display: "flex",
  alignItems: "center",
  justifyContent: "space-between",
  height: "35px",
  marginTop: "7px",
  padding: "0 4px 0 9px",
  borderTop: `1px solid ${vars.colour.row}`,
  fontSize: "11px",
  fontWeight: 600,
  letterSpacing: "0.07em",
  textTransform: "uppercase",
  color: vars.colour.quiet,
});

export const archived = style({
  display: "flex",
  alignItems: "center",
  gap: "5px",
  height: "24px",
  padding: "0 6px",
  borderRadius: "6px",
  fontWeight: 500,
  letterSpacing: 0,
  textTransform: "none",
  fontVariantNumeric: "tabular-nums",
  ":hover": { background: vars.colour.row, color: vars.colour.ink },
});

const fromRight = keyframes({ from: { transform: "translateX(70%)", opacity: 0 } });
const fromLeft = keyframes({ from: { transform: "translateX(-70%)", opacity: 0 } });

/** The tabs of a Space come in from the side on which it lies. */
export const carousel = style({
  selectors: {
    '&[data-way="right"]': { animation: `${fromRight} 0.32s ${quick}` },
    '&[data-way="left"]': { animation: `${fromLeft} 0.32s ${quick}` },
  },
});

export const archive = style({});

export const half = style({
  display: "flex",
  alignItems: "center",
  gap: "7px",
  flex: 1,
  minWidth: 0,
  selectors: {
    "& + &": { borderLeft: `1px solid ${vars.colour.quiet}`, paddingLeft: "9px" },
    [`${slot}:hover &:last-child`]: { paddingRight: "22px" },
  },
});

export const search = style({
  display: "flex",
  alignItems: "center",
  gap: "8px",
  height: "32px",
  padding: "0 9px",
  marginBottom: "6px",
  borderRadius: "8px",
  background: vars.colour.row,
});

globalStyle(`${search} input`, {
  flex: 1,
  minWidth: 0,
  border: 0,
  outline: 0,
  background: "none",
  "@media": { [phone]: { fontSize: "16px" } },
});
globalStyle(`${search}:focus-within`, { outline: `2px solid ${vars.colour.accent}` });
globalStyle(`${search} input::placeholder`, { color: vars.colour.quiet, opacity: 1 });

export const empty = style({ margin: "8px 9px", color: vars.colour.quiet });

export const strip = style({
  display: "flex",
  justifyContent: "center",
  gap: "8px",
  paddingTop: "8px",
  flex: "none",
});

export const spaceButton = style({
  display: "grid",
  placeItems: "center",
  width: "36px",
  height: "32px",
  borderRadius: "8px",
  color: vars.colour.quiet,
  opacity: 0.7,
  ":hover": { background: vars.colour.row, opacity: 1 },
  selectors: {
    '&[aria-pressed="true"]': { background: vars.colour.row, color: vars.colour.ink, opacity: 1 },
  },
  "@media": { [phone]: { width: "56px", height: "44px" } },
});
