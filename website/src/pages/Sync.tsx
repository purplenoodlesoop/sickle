import { useEffect, useState } from "preact/hooks";
import { Next } from "./Next.tsx";
import * as css from "./page.css.ts";

const example = "Trains to Lisbon";

/** What the relay would keep of this text, sealed as core/lib/src/sync/seal.dart seals a change. */
const useSealed = (text: string): string => {
  const [sealed, setSealed] = useState("");
  useEffect(() => {
    let isCurrent = true;
    const work = async () => {
      const { seal } = await import("./seal.ts");
      if (isCurrent) {
        setSealed(seal(text));
      }
    };
    work().catch(() => {
      setSealed("");
    });
    return () => {
      isCurrent = false;
    };
  }, [text]);
  return sealed;
};

const Demo = () => {
  const [text, setText] = useState(example);
  const sealed = useSealed(text);
  return (
    <div class={css.relay}>
      <label>
        <small>On your Mac</small>
        <input
          maxLength={60}
          onInput={(event) => {
            setText(event.currentTarget.value);
          }}
          spellcheck={false}
          type="text"
          value={text}
        />
      </label>
      <div>
        <small>What your server keeps</small>
        <code>{sealed === "" ? "…" : sealed}</code>
      </div>
      <div>
        <small>On your phone</small>
        <output>{text}</output>
      </div>
    </div>
  );
};

const steps = [
  {
    title: "Run the server",
    text: "It’s one program and one file, or a three-line module on NixOS.",
  },
  {
    title: "Start on one device",
    text: "It creates the key, which never goes to the server.",
  },
  {
    title: "Link the others",
    text: "Scan a code, or type a four-digit PIN that’s good for two minutes and three tries.",
  },
] as const;

export const Sync = () => (
  <article>
    <header class={css.head}>
      <h1>Sync your tabs through a server that can’t read them</h1>
      <p>
        You run the server yourself, and everything that leaves a device is sealed first with a key
        only your devices have. Type something and see what arrives.
      </p>
      <Demo />
    </header>
    <section class={css.section}>
      <h2>On a phone, the sidebar is a bar</h2>
      <p class={css.lead}>
        It’s at the bottom, where your thumb is. Swipe it sideways for the next tab or up for all of
        them, with the same Spaces, folders, and Favorites as on the Mac. This site does the same on
        a phone.
      </p>
    </section>
    <section class={css.section}>
      <h2>What the server does know</h2>
      <p class={css.lead}>
        That there’s a group, how many devices are in it, when each was last there, and the time and
        length of each change. It sees no address, title, or name.
      </p>
    </section>
    <section class={css.section}>
      <h2>Three steps, once</h2>
      <ol class={css.steps}>
        {steps.map((step) => (
          <li key={step.title}>
            <h3>{step.title}</h3>
            <p>{step.text}</p>
          </li>
        ))}
      </ol>
      <p class={css.lead}>
        Unlink a device, and the others change the key. It keeps what it had and gets nothing new.{" "}
        <a class={css.link} href="/docs/relay">
          How to run the server
        </a>
      </p>
    </section>
    <Next path="/get">Then all that’s missing is</Next>
  </article>
);
