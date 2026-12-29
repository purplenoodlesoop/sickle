(() => {
  const slop = 10;
  let mark = null;
  let timer = 0;
  let start = null;

  const fade = (delay) => {
    clearTimeout(timer);
    timer = setTimeout(() => {
      const gone = mark;
      mark = null;
      if (gone) {
        gone.style.opacity = "0";
        setTimeout(() => gone.remove(), 200);
      }
    }, delay);
  };

  const highlight = (target) => {
    const rects = Array.from(target.getClientRects()).filter((r) => r.width && r.height);
    if (!rects.length) return;
    clearTimeout(timer);
    mark?.remove();
    mark = document.createElement("div");
    mark.style.cssText =
      "position:absolute;left:0;top:0;pointer-events:none;z-index:2147483647;transition:opacity .2s ease-out;opacity:1";
    for (const rect of rects) {
      const piece = document.createElement("div");
      piece.style.cssText =
        `position:absolute;left:${rect.left + scrollX - 3}px;top:${rect.top + scrollY - 2}px;` +
        `width:${rect.width + 6}px;height:${rect.height + 4}px;border-radius:6px;` +
        "background:rgba(120,140,255,.28)";
      mark.appendChild(piece);
    }
    document.documentElement.appendChild(mark);
  };

  addEventListener(
    "touchstart",
    (event) => {
      if (event.touches.length !== 1) return fade(0);
      const target = event.target.closest?.("a[href], button, [role=button], summary, label");
      start = { x: event.touches[0].clientX, y: event.touches[0].clientY };
      if (target) highlight(target);
    },
    { passive: true, capture: true },
  );
  addEventListener(
    "touchmove",
    (event) => {
      const touch = event.touches[0];
      if (!start || !touch) return;
      if (Math.hypot(touch.clientX - start.x, touch.clientY - start.y) > slop) fade(0);
    },
    { passive: true, capture: true },
  );
  addEventListener("touchend", () => fade(140), { passive: true, capture: true });
  addEventListener("touchcancel", () => fade(140), { passive: true, capture: true });
  addEventListener("contextmenu", () => fade(900), { capture: true });
})();
