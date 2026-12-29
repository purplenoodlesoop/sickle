import preact from "@preact/preset-vite";
import { vanillaExtractPlugin } from "@vanilla-extract/vite-plugin";
import { defineConfig } from "vite";
import { tabs } from "./src/open/tabs.ts";
import { markdown } from "./plugins/markdown.ts";

export default defineConfig({
  plugins: [
    markdown(),
    vanillaExtractPlugin(),
    preact({
      prerender: {
        enabled: true,
        renderTarget: "#app",
        additionalPrerenderRoutes: ["/404", ...tabs.map((tab) => `/tab/${tab.id}`)],
      },
    }),
  ],
  build: {
    target: "es2022",
  },
});
