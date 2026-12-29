type Document = {
  readonly meta: { readonly [key: string]: string };
  readonly html: string;
};

export type DocPage = {
  readonly path: string;
  readonly title: string;
  readonly order: number;
  readonly html: string;
};

const base = "../content/docs/";

const documents = import.meta.glob<Document>("../content/docs/*.md", { eager: true });

const toPage = (file: string, document: Document): DocPage => {
  const name = file.slice(base.length).replace(/\.md$/u, "");
  return {
    path: `/docs/${name}`,
    title: document.meta["title"] ?? name,
    order: Number(document.meta["order"] ?? "999"),
    html: document.html,
  };
};

export const docPages: readonly DocPage[] = Object.entries(documents)
  .map(([file, document]) => toPage(file, document))
  .toSorted((one, other) => one.order - other.order);
