import type { ComponentType } from "preact";
import { docPages } from "../content.ts";
import { tabAt } from "../places.ts";
import { DocPage } from "./DocPage.tsx";
import { Get } from "./Get.tsx";
import { Light } from "./Light.tsx";
import { NotFound } from "./NotFound.tsx";
import { Order } from "./Order.tsx";
import { Private } from "./Private.tsx";
import { Sync } from "./Sync.tsx";
import { TabPage } from "./TabPage.tsx";

const own: { readonly [path: string]: ComponentType } = {
  "/": Order,
  "/light": Light,
  "/private": Private,
  "/sync": Sync,
  "/get": Get,
};

/** The page of a path. One that lies over or beside another has no buttons of its own. */
export const PageAt = ({
  path,
  isAlone = true,
}: {
  readonly path: string;
  readonly isAlone?: boolean;
}) => {
  const Own = own[path];
  if (Own !== undefined) {
    return <Own />;
  }
  const tab = tabAt(path);
  if (tab !== undefined) {
    return <TabPage isAlone={isAlone} tab={tab} />;
  }
  const doc = docPages.findIndex((page) => page.path === path);
  return doc === -1 ? <NotFound /> : <DocPage at={doc} isAlone={isAlone} />;
};
