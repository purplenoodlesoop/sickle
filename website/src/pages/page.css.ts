import { globalStyle, style } from "@vanilla-extract/css";
import { phone, vars } from "../app/theme.css.ts";

const narrow = "(max-width: 700px)";
const side = "clamp(22px, 7.5cqw, 120px)";

const heading = {
  fontFamily: vars.font.display,
  fontWeight: 700,
  letterSpacing: "-0.025em",
  textWrap: "balance",
} as const;

globalStyle("h1", {
  ...heading,
  margin: "0 0 20px",
  maxWidth: "13em",
  fontSize: "clamp(42px, 6.4cqw, 88px)",
  lineHeight: 0.98,
});

globalStyle("h2", {
  ...heading,
  margin: "0 0 14px",
  maxWidth: "18em",
  fontSize: "clamp(29px, 3.5cqw, 46px)",
  lineHeight: 1.05,
});

globalStyle("h3", {
  ...heading,
  margin: "0 0 6px",
  fontSize: "23px",
  letterSpacing: "-0.01em",
  lineHeight: 1.15,
});

export const hero = style({
  position: "relative",
  display: "flex",
  alignItems: "flex-start",
  minHeight: "calc(100dvh - 18px)",
  padding: `clamp(48px, 13dvh, 150px) ${side} 40px`,
  "@media": { [phone]: { minHeight: "calc(100dvh - 60px)", paddingTop: "max(44px, 8dvh)" } },
});

export const heroText = style({ position: "relative", zIndex: 1 });

globalStyle(`${heroText} h1`, { maxWidth: "9.5em", fontSize: "clamp(44px, 7.4cqw, 104px)" });

globalStyle(`${heroText} > p`, {
  margin: "0 0 22px",
  maxWidth: "29em",
  fontSize: "clamp(17px, 1.7cqw, 21px)",
  lineHeight: 1.45,
  color: vars.colour.text,
});

export const act = style({ display: "flex", flexWrap: "wrap", alignItems: "center", gap: "12px" });

globalStyle(`${act} + p`, { marginTop: "38px" });

export const button = style({
  display: "inline-flex",
  alignItems: "center",
  gap: "9px",
  minHeight: "50px",
  padding: "0 24px",
  borderRadius: "14px",
  fontSize: "17px",
  fontWeight: 600,
  color: vars.colour.onAccent,
  background: vars.colour.accent,
  transition: "transform 0.15s cubic-bezier(0.2, 0, 0, 1)",
  ":hover": { transform: "translateY(-1px)" },
  ":active": { transform: "scale(0.98)" },
  ":disabled": { cursor: "progress" },
});

export const quietButton = style({
  display: "inline-flex",
  alignItems: "center",
  gap: "9px",
  minHeight: "50px",
  padding: "0 18px",
  borderRadius: "14px",
  fontSize: "17px",
  fontWeight: 500,
  background: vars.colour.raised,
  boxShadow: `inset 0 0 0 1px ${vars.colour.line}`,
  ":hover": { background: vars.colour.page },
});

/** What a phone has no room for, and Sickle on a phone does not do either. */
export const desk = style({ "@media": { [phone]: { display: "none" } } });

globalStyle(`a${desk}, div${desk}`, { "@media": { [phone]: { display: "none" } } });

export const head = style({
  padding: `clamp(48px, 13dvh, 150px) ${side} 24px`,
  "@media": { [phone]: { paddingTop: "max(44px, 8dvh)" } },
});

globalStyle(`${head} > p`, {
  margin: 0,
  maxWidth: "34em",
  fontSize: "clamp(17px, 1.7cqw, 21px)",
  lineHeight: 1.48,
  color: vars.colour.textQuiet,
});

export const section = style({ padding: `clamp(28px, 4.2cqw, 54px) ${side}` });

export const lead = style({
  margin: "0 0 26px",
  maxWidth: "35em",
  fontSize: "18px",
  lineHeight: 1.5,
  color: vars.colour.textQuiet,
});

export const small = style({
  margin: "14px 0 0",
  maxWidth: "46em",
  fontSize: "14px",
  lineHeight: 1.5,
  color: vars.colour.textQuiet,
});

export const link = style({
  color: vars.colour.accent,
  textDecoration: "underline",
  textDecorationThickness: "1.5px",
  textUnderlineOffset: "3px",
});

export const tiers = style({
  display: "grid",
  gridTemplateColumns: "repeat(3, 1fr)",
  gap: "34px",
  margin: "30px 0 44px",
  "@container": { [narrow]: { gridTemplateColumns: "1fr", gap: "30px" } },
});

globalStyle(`${tiers} > div > svg`, { color: vars.colour.accent, marginBottom: "12px" });
globalStyle(`${tiers} p`, {
  margin: "0 0 10px",
  fontSize: "16px",
  lineHeight: 1.48,
  color: vars.colour.textQuiet,
});

export const spaces = style({
  display: "grid",
  gridTemplateColumns: "repeat(4, 1fr)",
  gap: "12px",
  "@container": { [narrow]: { gridTemplateColumns: "1fr 1fr" } },
});

export const spaceCard = style({
  display: "grid",
  gap: "26px",
  justifyItems: "start",
  padding: "18px 20px",
  borderRadius: "16px",
  fontSize: "20px",
  fontWeight: 600,
  color: "oklch(0.25 0.08 var(--own))",
  background: "linear-gradient(oklch(0.9 0.07 var(--own)), oklch(0.8 0.11 var(--own)))",
  transition: "transform 0.18s cubic-bezier(0.2, 0, 0, 1)",
  ":hover": { transform: "translateY(-2px)" },
  selectors: {
    '&[data-dark="true"]': {
      color: "oklch(0.95 0.02 var(--own))",
      background: "linear-gradient(oklch(0.24 0.08 var(--own)), oklch(0.36 0.12 var(--own)))",
    },
    '&[aria-pressed="true"]': {
      boxShadow: `0 0 0 3px ${vars.colour.page}, 0 0 0 6px oklch(0.6 0.18 var(--own))`,
    },
  },
});

export const links = style({
  display: "grid",
  gridTemplateColumns: "repeat(3, minmax(0, 1fr))",
  gap: "16px",
  marginTop: "26px",
  "@container": { "(max-width: 900px)": { gridTemplateColumns: "minmax(0, 1fr)" } },
});

globalStyle(`${links} > div:not(${desk})`, { display: "flex" });
globalStyle(`${links} > div`, {
  flexDirection: "column",
  alignItems: "flex-start",
  padding: "22px",
  borderRadius: "18px",
  background: vars.colour.raised,
});
globalStyle(`${links} > ${desk}`, {
  display: "flex",
  "@media": { [phone]: { display: "none" } },
});
globalStyle(`${links} p`, {
  margin: "0 0 20px",
  fontSize: "16px",
  lineHeight: 1.48,
  color: vars.colour.textQuiet,
});
globalStyle(`${links} > div > a`, {
  minHeight: "44px",
  marginTop: "auto",
  maxWidth: "100%",
  fontSize: "15.5px",
  color: vars.colour.accent,
  background: vars.colour.page,
});

export const message = style({
  marginTop: "auto",
  padding: "11px 15px",
  borderRadius: "16px 16px 16px 4px",
  fontSize: "15.5px",
  lineHeight: 1.45,
  overflowWrap: "anywhere",
  background: vars.colour.page,
  boxShadow: `inset 0 0 0 1px ${vars.colour.line}`,
});

globalStyle(`${message} small`, { display: "block", color: vars.colour.textQuiet });
globalStyle(`${message} a`, {
  color: vars.colour.accent,
  textDecoration: "underline",
  textUnderlineOffset: "3px",
});

export const rule = style({});

globalStyle(`${links} ${rule}`, {
  display: "flex",
  flexWrap: "wrap",
  alignItems: "center",
  gap: "9px",
  fontSize: "15px",
  color: vars.colour.text,
});
globalStyle(`${rule} code`, { fontFamily: vars.font.code, fontSize: "13.5px" });
globalStyle(`${rule} span`, {
  display: "inline-flex",
  alignItems: "center",
  gap: "6px",
  padding: "3px 10px",
  borderRadius: "8px",
  color: "oklch(0.25 0.08 152)",
  background: "oklch(0.88 0.08 152)",
});

export const bar = style({
  display: "flex",
  alignItems: "center",
  gap: "13px",
  width: "min(560px, 100%)",
  height: "62px",
  padding: "0 20px",
  borderRadius: "16px",
  fontSize: "20px",
  cursor: "text",
  color: vars.colour.textQuiet,
  background: vars.colour.page,
  boxShadow: `0 0 0 1px ${vars.colour.line}, 0 12px 40px rgb(0 0 0 / 0.13)`,
});

export const next = style({
  display: "flex",
  alignItems: "center",
  justifyContent: "space-between",
  gap: "20px",
  margin: `20px ${side} clamp(34px, 6cqw, 74px)`,
  padding: "24px 26px",
  borderRadius: "18px",
  fontFamily: vars.font.display,
  fontSize: "clamp(24px, 3cqw, 34px)",
  fontWeight: 700,
  letterSpacing: "-0.02em",
  lineHeight: 1.1,
  background: vars.colour.raised,
  ":hover": { background: vars.colour.accent, color: vars.colour.onAccent },
});

globalStyle(`${next} small`, {
  display: "block",
  marginBottom: "5px",
  fontFamily: vars.font.system,
  fontSize: "15px",
  fontWeight: 400,
  letterSpacing: 0,
});
globalStyle(`${next} svg`, { flex: "none" });

export const bars = style({
  width: "100%",
  maxWidth: "860px",
  margin: "0 0 44px",
  borderCollapse: "collapse",
  "@container": { [narrow]: { display: "block" } },
});

globalStyle(`${bars} caption`, {
  ...heading,
  paddingBottom: "16px",
  textAlign: "left",
  fontSize: "25px",
  letterSpacing: "-0.015em",
  "@container": { [narrow]: { display: "block" } },
});
globalStyle(`${bars} thead`, {
  position: "absolute",
  width: "1px",
  height: "1px",
  overflow: "hidden",
  clipPath: "inset(50%)",
});
globalStyle(`${bars} tbody, ${bars} tr`, { display: "block" });
globalStyle(`${bars} tr`, {
  display: "grid",
  gridTemplateColumns: "190px 1fr",
  gap: "5px 18px",
  padding: "13px 0",
  borderTop: `1px solid ${vars.colour.line}`,
  "@container": { [narrow]: { gridTemplateColumns: "1fr" } },
});
globalStyle(`${bars} tbody th`, {
  gridRow: "span 2",
  textAlign: "left",
  fontSize: "16px",
  fontWeight: 500,
  "@container": { [narrow]: { gridRow: "auto" } },
});
globalStyle(`${bars} td`, {
  position: "relative",
  display: "flex",
  alignItems: "center",
  gap: "10px",
  padding: 0,
  fontSize: "15px",
  fontVariantNumeric: "tabular-nums",
});
globalStyle(`${bars} td::before`, {
  content: "attr(data-who)",
  width: "50px",
  flex: "none",
  fontSize: "14px",
  color: vars.colour.textQuiet,
});
globalStyle(`${bars} td::after`, {
  content: '""',
  order: -1,
  position: "relative",
  height: "20px",
  width: "calc(var(--part) * (100% - 170px))",
  minWidth: "3px",
  borderRadius: "4px 10px 10px 4px",
  background: vars.colour.textQuiet,
  opacity: 0.45,
});
globalStyle(`${bars} td[data-who="Sickle"]::after`, { background: vars.colour.accent, opacity: 1 });

export const facts = style({ margin: "24px 0 0", maxWidth: "860px" });

globalStyle(`${facts} > div`, {
  display: "grid",
  gridTemplateColumns: "minmax(0, 2fr) minmax(0, 3fr)",
  gap: "4px 26px",
  padding: "15px 0",
  borderTop: `1px solid ${vars.colour.line}`,
  "@container": { [narrow]: { gridTemplateColumns: "1fr" } },
});
globalStyle(`${facts} dt`, { fontSize: "18px", fontWeight: 600, lineHeight: 1.35 });
globalStyle(`${facts} dd`, {
  margin: 0,
  fontSize: "17px",
  lineHeight: 1.45,
  color: vars.colour.textQuiet,
});

export const relay = style({
  display: "grid",
  gridTemplateColumns: "1fr 1.25fr 1fr",
  gap: "12px",
  marginTop: "38px",
  maxWidth: "1000px",
  "@container": { [narrow]: { gridTemplateColumns: "1fr" } },
});

globalStyle(`${relay} > *`, {
  display: "flex",
  flexDirection: "column",
  gap: "10px",
  minWidth: 0,
  minHeight: "132px",
  padding: "16px 18px",
  borderRadius: "16px",
  fontSize: "18px",
  fontWeight: 600,
  background: vars.colour.raised,
  "@container": { [narrow]: { minHeight: 0 } },
});
globalStyle(`${relay} small`, { fontSize: "14px", fontWeight: 400, color: vars.colour.textQuiet });
globalStyle(`${relay} input`, {
  width: "100%",
  padding: "8px 11px",
  margin: "-3px -5px 0",
  border: 0,
  borderRadius: "9px",
  fontWeight: 600,
  background: vars.colour.page,
  boxShadow: `inset 0 0 0 1px ${vars.colour.line}`,
});
globalStyle(`${relay} code`, {
  overflowWrap: "anywhere",
  fontFamily: vars.font.code,
  fontSize: "12.5px",
  fontWeight: 400,
  lineHeight: 1.55,
  minHeight: "6.2em",
  color: vars.colour.accent,
});
globalStyle(`${relay} output`, { overflowWrap: "anywhere" });

export const steps = style({
  display: "grid",
  gridTemplateColumns: "repeat(3, 1fr)",
  gap: "30px",
  margin: "28px 0 40px",
  padding: 0,
  listStyle: "none",
  counterReset: "step",
  "@container": { [narrow]: { gridTemplateColumns: "1fr", gap: "26px" } },
});

globalStyle(`${steps} li`, { counterIncrement: "step" });
globalStyle(`${steps} li::before`, {
  content: "counter(step)",
  display: "block",
  marginBottom: "6px",
  fontFamily: vars.font.display,
  fontSize: "52px",
  fontWeight: 700,
  lineHeight: 1,
  color: vars.colour.accent,
});
globalStyle(`${steps} p`, {
  margin: 0,
  fontSize: "16px",
  lineHeight: 1.48,
  color: vars.colour.textQuiet,
});

export const ways = style({
  display: "grid",
  gridTemplateColumns: "repeat(2, minmax(0, 1fr))",
  gap: "44px",
  "@container": {
    "(max-width: 860px)": { gridTemplateColumns: "minmax(0, 1fr)", gap: "48px" },
  },
});

globalStyle(`${ways} > div`, { minWidth: 0 });
globalStyle(`${ways} p`, {
  maxWidth: "27em",
  fontSize: "16px",
  lineHeight: 1.5,
  color: vars.colour.textQuiet,
});

globalStyle("pre", {
  margin: "16px 0",
  padding: "17px 19px",
  borderRadius: "14px",
  overflowX: "auto",
  fontFamily: vars.font.code,
  fontSize: "14px",
  lineHeight: 1.65,
  background: vars.colour.raised,
});
globalStyle(`${ways} pre`, { whiteSpace: "pre-wrap", overflowWrap: "anywhere" });
globalStyle("pre code", { fontFamily: "inherit", fontSize: "inherit" });
globalStyle(`${small} code`, { fontFamily: vars.font.code, fontSize: "0.94em" });

export const footer = style({
  display: "flex",
  flexWrap: "wrap",
  gap: "10px 26px",
  padding: `26px ${side} 54px`,
  fontSize: "16px",
  color: vars.colour.textQuiet,
});

export const tabPage = style({ padding: `clamp(40px, 11cqw, 150px) ${side} 60px` });

globalStyle(`${tabPage} h1`, { fontSize: "clamp(36px, 6.4cqw, 76px)" });
globalStyle(`${tabPage} p`, {
  margin: "0 0 12px",
  maxWidth: "28em",
  fontSize: "20px",
  lineHeight: 1.45,
});

export const site = style({});

globalStyle(`${tabPage} ${site}`, {
  display: "flex",
  alignItems: "center",
  gap: "10px",
  marginBottom: "18px",
  fontSize: "16px",
  color: vars.colour.textQuiet,
});
globalStyle(`${tabPage} ${act}`, { marginTop: "26px" });

export const docs = style({
  padding: `clamp(48px, 10dvh, 110px) ${side} 70px`,
  fontSize: "17px",
});

export const prose = style({ maxWidth: "44em", fontSize: "17px", lineHeight: 1.58 });

globalStyle(`${prose} h1`, { fontSize: "clamp(38px, 5cqw, 58px)" });
globalStyle(`${prose} h2`, { margin: "42px 0 10px", fontSize: "27px" });
globalStyle(`${prose} h3`, { margin: "28px 0 6px", fontSize: "20px" });
globalStyle(`${prose} p, ${prose} ul, ${prose} ol`, { margin: "0 0 16px" });
globalStyle(`${prose} ul, ${prose} ol`, { paddingLeft: "1.3em" });
globalStyle(`${prose} li`, { marginBottom: "6px" });
globalStyle(`${prose} a`, {
  color: vars.colour.accent,
  textDecoration: "underline",
  textUnderlineOffset: "3px",
});
globalStyle(`${prose} :not(pre) > code`, {
  padding: "0.12em 0.38em",
  borderRadius: "6px",
  fontFamily: vars.font.code,
  fontSize: "0.86em",
  background: vars.colour.raised,
});
globalStyle(`${prose} .table`, { overflowX: "auto", margin: "0 0 20px" });
globalStyle(`${prose} table`, { width: "100%", borderCollapse: "collapse", fontSize: "16px" });
globalStyle(`${prose} th, ${prose} td`, {
  padding: "9px 14px 9px 0",
  textAlign: "left",
  verticalAlign: "top",
  borderBottom: `1px solid ${vars.colour.line}`,
});
globalStyle(`${prose} td:last-child`, { whiteSpace: "nowrap" });
