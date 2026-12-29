import { useEffect } from "preact/hooks";

/** Whether something between the finger and the page can scroll by itself. */
const scrolls = (target: EventTarget | null): boolean => {
  for (let at = target instanceof Element ? target : null; at !== null; at = at.parentElement) {
    const isScroller = ["auto", "scroll"].includes(getComputedStyle(at).overflowY);
    if (isScroller && at.scrollHeight > at.clientHeight) {
      return true;
    }
  }
  return false;
};

/** While something lies over the page, a finger does not scroll the page under it. A phone's browser
 * would also hide and show its bars with that, and move what is held to the bottom. */
export const useStillPage = (isCovered: boolean) => {
  useEffect(() => {
    if (!isCovered) {
      return undefined;
    }
    const hold = (event: TouchEvent) => {
      if (event.touches.length === 1 && event.cancelable && !scrolls(event.target)) {
        event.preventDefault();
      }
    };
    const root = document.documentElement;
    root.dataset["covered"] = "true";
    document.addEventListener("touchmove", hold, { passive: false });
    return () => {
      delete root.dataset["covered"];
      document.removeEventListener("touchmove", hold);
    };
  }, [isCovered]);
};
