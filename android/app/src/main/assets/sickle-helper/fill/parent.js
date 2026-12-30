"use strict";

// GeckoView remembers the login form of one page for the whole browser, that of the page that showed one
// last. A page that is loaded in another tab so takes the offer to fill in from the one that is looked at.
// Here every tab has a memory of its own. No page waits for this: one that was there before is taken over
// when it is next heard of. And when something in here fails, GeckoView does as it did before.
this.fill = class extends ExtensionAPI {
  onStartup() {
    try {
      this.apart();
    } catch (error) {
      Cu.reportError(error);
    }
    try {
      Services.ppmm.loadProcessScript(this.extension.rootURI.resolve("fill/child.js"), true);
    } catch (error) {
      Cu.reportError(error);
    }
  }

  apart() {
    const { gAutofillManager: shared } = ChromeUtils.importESModule(
      "resource://gre/modules/GeckoViewAutofill.sys.mjs",
    );
    const { GeckoViewAutoFillParent } = ChromeUtils.importESModule(
      "resource:///actors/GeckoViewAutoFillParent.sys.mjs",
    );
    if (Object.hasOwn(shared, "ensure")) return;

    const usual = { ensure: shared.ensure, get: shared.get, delete: shared.delete };
    const Memory = shared.constructor;
    const Form = new Memory().ensure("", { sendRequest() {} }).constructor;
    const tabs = new WeakMap();
    const documents = new Map();

    const memoryOf = (document, tab) => {
      if (!documents.has(document) && tab) {
        if (!tabs.has(tab)) tabs.set(tab, new Memory());
        const memory = tabs.get(tab);
        if (shared.sessions.has(document)) {
          // Android has the fields of this page already. A start would make it forget them.
          memory.sessions.add(document);
          memory.autofill ??= new Form(document, tab);
        }
        documents.set(document, memory);
      }
      return documents.get(document);
    };
    const or = (name, own) =>
      function (document, tab) {
        try {
          return own(document, tab);
        } catch (error) {
          Cu.reportError(error);
          return usual[name].call(shared, document, tab);
        }
      };
    shared.ensure = or("ensure", (document, tab) => memoryOf(document, tab)?.ensure(document, tab) ?? null);
    shared.get = or("get", (document, tab) => {
      const memory = memoryOf(document, tab);
      return memory?.autofill ? memory.get(document) : null;
    });
    shared.delete = or("delete", (document) => {
      if (documents.has(document)) documents.get(document).delete(document);
      else usual.delete.call(shared, document);
      documents.delete(document);
      shared.sessions.delete(document);
    });
    Object.defineProperty(GeckoViewAutoFillParent.prototype, "autofill", {
      configurable: true,
      get() {
        return shared.get(this.sessionId, this.eventDispatcher);
      },
    });
  }
};
