import { useEffect, useRef, useState } from "preact/hooks";
import { PageAt } from "../pages/PageAt.tsx";
import { nameOf, titleOf } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { CommandBar } from "./CommandBar.tsx";
import { Little } from "./Little.tsx";
import { Peek } from "./Peek.tsx";
import { PhoneBar } from "./PhoneBar.tsx";
import { Sidebar } from "./Sidebar.tsx";
import { useStillPage } from "./still.ts";
import { Toast } from "./Toast.tsx";
import * as css from "./window.css.ts";

/** What a dragged tab carries, beside its address. */
const carried = "text/x-sickle";

/** The line between two pages. */
const Divider = () => {
  const { state, dispatch } = useBrowser();
  const line = useRef<HTMLDivElement>(null);
  const share = state.split?.share ?? 0.5;
  const pull = (x: number) => {
    const box = line.current?.parentElement?.getBoundingClientRect();
    if (box !== undefined) {
      dispatch({ kind: "share", share: (x - box.left) / box.width });
    }
  };
  return (
    <div
      aria-label="Between the two pages"
      aria-orientation="vertical"
      aria-valuemax={80}
      aria-valuemin={20}
      aria-valuenow={Math.round(share * 100)}
      class={css.divider}
      onKeyDown={(event) => {
        const step = { ArrowLeft: -0.05, ArrowRight: 0.05 }[event.key];
        if (step !== undefined) {
          dispatch({ kind: "share", share: share + step });
        }
      }}
      onPointerDown={(event) => {
        event.currentTarget.setPointerCapture(event.pointerId);
      }}
      onPointerMove={(event) => {
        if (event.currentTarget.hasPointerCapture(event.pointerId)) {
          pull(event.clientX);
        }
      }}
      ref={line}
      role="separator"
      tabIndex={0}
    />
  );
};

/** The page, or two of them. A tab that is dropped on it goes beside it. */
const Stage = () => {
  const { state, path, isSplit, putBeside } = useBrowser();
  const page = useRef<HTMLElement>(null);
  const isFirst = useRef(true);
  const [isOver, setOver] = useState(false);
  useEffect(() => {
    if (isFirst.current) {
      isFirst.current = false;
      return;
    }
    document.title = titleOf(path);
    page.current?.scrollTo({ top: 0, behavior: "instant" });
    globalThis.scrollTo({ top: 0, behavior: "instant" });
  }, [path]);
  return (
    <div
      class={css.stage}
      data-over={isOver}
      data-split={isSplit}
      onDragLeave={(event) => {
        if (event.target === event.currentTarget || !(event.relatedTarget instanceof Node)) {
          setOver(false);
        }
      }}
      onDragOver={(event) => {
        if (event.dataTransfer?.types.includes(carried) === true) {
          event.preventDefault();
          setOver(true);
        }
      }}
      onDrop={(event) => {
        const dropped = event.dataTransfer?.getData(carried) ?? "";
        setOver(false);
        if (dropped !== "" && dropped !== path) {
          event.preventDefault();
          putBeside(dropped);
        }
      }}
      style={{ "--share": String(state.split?.share ?? 0.5) }}
    >
      <main class={css.page} id="page" ref={page} tabIndex={-1}>
        <PageAt path={path} />
      </main>
      {isSplit && state.split !== null ? (
        <>
          <Divider />
          <section aria-label={nameOf(state.split.right)} class={`${css.page} ${css.second}`}>
            <PageAt isAlone={false} path={state.split.right} />
          </section>
        </>
      ) : null}
      <div aria-hidden="true" class={css.dropHere} />
    </div>
  );
};

export const Window = () => {
  const { state, dispatch } = useBrowser();
  useStillPage(state.isSheetOpen || state.isBarOpen || state.peek !== null);
  useEffect(() => {
    const listen = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        dispatch({ kind: "sheet", isOpen: false });
      }
    };
    globalThis.addEventListener("keydown", listen);
    return () => {
      globalThis.removeEventListener("keydown", listen);
    };
  }, [dispatch]);
  return (
    <div class={css.window}>
      <a class={css.skip} href="#page">
        To the page
      </a>
      <Sidebar />
      <Stage />
      <button
        aria-label="Close the tabs"
        class={css.backdrop}
        data-open={state.isSheetOpen}
        onClick={() => {
          dispatch({ kind: "sheet", isOpen: false });
        }}
        tabIndex={-1}
        type="button"
      />
      <PhoneBar />
      <Little />
      <Peek />
      <Toast />
      <CommandBar />
    </div>
  );
};
