import { useEffect } from "preact/hooks";
import { useBrowser } from "./browser.tsx";
import * as css from "./over.css.ts";

/** Says that a rule has moved a link, and takes it back. */
export const Toast = () => {
  const { state, space, dispatch, undoRoute } = useBrowser();
  const { moved } = state;
  useEffect(() => {
    if (moved === null) {
      return undefined;
    }
    const over = setTimeout(() => {
      dispatch({ kind: "settled" });
    }, 9000);
    return () => {
      clearTimeout(over);
    };
  }, [moved, dispatch]);
  return (
    <div aria-live="polite" class={css.toasts}>
      {moved === null ? null : (
        <div class={css.toast}>
          Opened in {space.name}
          <button onClick={undoRoute} type="button">
            Undo
          </button>
        </div>
      )}
    </div>
  );
};
