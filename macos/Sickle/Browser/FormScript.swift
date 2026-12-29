import Foundation

enum FormScript {
    static let handler = "sickleForm"

    static let source = """
    (() => {
      let reported = false;
      const report = (dirty) => {
        if (reported === dirty) return;
        reported = dirty;
        window.webkit.messageHandlers.\(handler).postMessage(dirty);
      };
      document.addEventListener('input', () => report(true), true);
      document.addEventListener('submit', () => report(false), true);
      document.addEventListener('reset', () => report(false), true);
    })();
    """
}
