if (window.top === window) {
  const links = document.querySelectorAll(
    'link[rel~="icon"], link[rel="apple-touch-icon"], link[rel="apple-touch-icon-precomposed"]'
  );
  const icons = Array.from(links, (link) => link.href).filter(Boolean);
  browser.runtime
    .sendMessage("tab")
    .catch(() => null)
    .then((tab) => browser.runtime.sendNativeMessage("sickle", { icons, page: location.href, tab }));
}
