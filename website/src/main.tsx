import { hydrate, prerender as render } from "preact-iso";
import { App } from "./app/App.tsx";
import { pathOf, titleOf } from "./places.ts";

if ("document" in globalThis) {
  const root = globalThis.document.querySelector("#app");
  if (root !== null) {
    hydrate(<App />, root);
  }
}

export const prerender = async (data: { readonly url: string }) => {
  const { html, links } = await render(<App />);
  return { html, links, head: { title: titleOf(pathOf(data.url)), lang: "en" } };
};
