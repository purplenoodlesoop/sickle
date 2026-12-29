(() => {
  const chosen = new Set(["button", "checkbox", "color", "file", "image", "radio", "range", "reset", "submit"]);
  const touched = new Set();
  let reported = false;
  let looking = 0;

  const holds = (field) => {
    if (!field.isConnected) return false;
    const text = field.isContentEditable ? field.textContent : field.value;
    return typeof text === "string" && text.trim() !== "";
  };

  const say = (typed) => {
    if (typed === reported) return;
    reported = typed;
    browser.runtime.sendNativeMessage("sickle", { typed });
  };

  const look = () => {
    for (const field of touched) if (!field.isConnected) touched.delete(field);
    say(Array.from(touched).some(holds));
  };

  // A page that sends what was typed by itself empties the field a moment later and says nothing of it.
  const soon = () => {
    clearTimeout(looking);
    looking = setTimeout(look, 500);
  };

  addEventListener(
    "input",
    (event) => {
      const field = event.composedPath()[0];
      if (!event.isTrusted || chosen.has(field?.type)) return;
      touched.add(field);
      if (!reported) look();
      soon();
    },
    true,
  );
  for (const sent of ["submit", "reset"]) {
    addEventListener(
      sent,
      () => {
        touched.clear();
        look();
      },
      true,
    );
  }
  // The page goes, and comes back as it was with the way back.
  addEventListener("pagehide", () => say(false), true);
  addEventListener("pageshow", look, true);
  for (const done of ["keyup", "click"]) addEventListener(done, () => touched.size && soon(), true);
})();
