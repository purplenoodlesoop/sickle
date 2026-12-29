import { useLayoutEffect, useRef } from "preact/hooks";
import { PageAt } from "../pages/PageAt.tsx";
import { nameOf } from "../places.ts";
import { useBrowser } from "./browser.tsx";
import { Icon } from "./Icon.tsx";
import * as css from "./over.css.ts";

/** A page over the page. */
export const Peek = () => {
  const { state, dispatch, open } = useBrowser();
  const dialog = useRef<HTMLDialogElement>(null);
  const { peek } = state;
  const close = () => {
    dispatch({ kind: "peek", path: null });
  };
  useLayoutEffect(() => {
    if (peek === null) {
      dialog.current?.close();
    } else {
      dialog.current?.showModal();
    }
  }, [peek]);
  return (
    <dialog
      aria-label={peek === null ? "Peek" : nameOf(peek)}
      class={css.peek}
      onCancel={(event) => {
        event.preventDefault();
        close();
      }}
      onClick={(event) => {
        if (event.target === dialog.current) {
          close();
        }
      }}
      ref={dialog}
    >
      {peek === null ? null : (
        <>
          <div class={css.tools}>
            <button
              onClick={() => {
                close();
                open(peek);
              }}
              type="button"
            >
              Open as tab
            </button>
            <button
              class={css.desk}
              onClick={() => {
                dispatch({ kind: "little", path: peek });
              }}
              type="button"
            >
              Little window
            </button>
            <button aria-label="Close" class={css.last} onClick={close} type="button">
              <Icon name="close" size={18} />
            </button>
          </div>
          <PageAt isAlone={false} path={peek} />
        </>
      )}
    </dialog>
  );
};
