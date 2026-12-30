import Foundation

/// Tells whether a page holds text that somebody typed and that is still there. A chat that has
/// sent its message, a search that was cleared and a field set back to what it held are not held.
enum FormScript {
    static let handler = "sickleForm"

    static let source = """
    (() => {
      const frame = Math.random().toString(36).slice(2);
      const first = new WeakMap();
      let edited = [];
      let reported = false;
      let timer = null;
      const value = (field) => 'value' in field ? String(field.value)
        : field.textContent.replace(/[\\u200b\\ufeff]/g, '').trim()
          + '\\u0000'.repeat(field.querySelectorAll('img, video').length);
      const chosen = (field) => field.localName === 'select'
        || ['checkbox', 'radio', 'range', 'color'].includes(field.type);
      // An editor that types into a field nobody sees keeps the text itself: what is left in that
      // field says nothing.
      const hidden = (field) => {
        const box = field.getBoundingClientRect();
        return box.width < 8 || box.height < 8;
      };
      const field = (event) => {
        const at = event.composedPath()[0];
        const element = at instanceof Element ? at : at?.parentElement;
        if (!element) return null;
        if ('value' in element) return element;
        let host = element.closest('[contenteditable]');
        while (host?.parentElement?.isContentEditable) host = host.parentElement;
        return host ?? null;
      };
      const report = (dirty) => {
        if (reported === dirty) return;
        reported = dirty;
        window.webkit.messageHandlers.\(handler).postMessage({ frame, dirty });
      };
      const check = () => {
        edited = edited.filter((e) => e.blind || e.field.isConnected
          && value(e.field) !== e.before && value(e.field) !== '');
        report(edited.length > 0);
      };
      const again = () => {
        check();
        if (edited.length) timer = setTimeout(check, 5000);
      };
      // A page clears its field a moment after the key or the click that sent it, or once its
      // server has answered.
      const soon = () => {
        if (!edited.length) return;
        clearTimeout(timer);
        timer = setTimeout(again, 400);
      };
      const remember = (event) => {
        const at = field(event);
        if (at && !first.has(at)) first.set(at, value(at));
      };
      const forget = () => { edited = []; report(false); };
      document.addEventListener('focusin', remember, true);
      document.addEventListener('beforeinput', remember, true);
      document.addEventListener('input', (event) => {
        const at = field(event);
        if (at && chosen(at) && !at.form) return;
        if (!edited.some((e) => e.field === at)) {
          const blind = !at || chosen(at) || at.type === 'file' || hidden(at);
          edited.push({ field: at, before: first.get(at), blind });
        }
        report(true);
        soon();
      }, true);
      for (const kind of ['keyup', 'click', 'focusout', 'visibilitychange']) {
        document.addEventListener(kind, soon, true);
      }
      window.addEventListener('pagehide', () => report(false));
      window.addEventListener('pageshow', check);
      document.addEventListener('submit', forget, true);
      document.addEventListener('reset', forget, true);
    })();
    """
}
