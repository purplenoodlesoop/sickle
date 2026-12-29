browser.runtime.onMessage.addListener((message, sender) =>
  Promise.resolve(message === "tab" && sender.tab ? sender.tab.id : null),
);
