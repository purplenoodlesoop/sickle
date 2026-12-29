import Foundation

enum ScrollScript {
    static let handler = "sickleScroll"

    static let source = """
    (() => {
      let timer = null;
      const report = () => {
        timer = null;
        window.webkit.messageHandlers.\(handler).postMessage(window.scrollY || 0);
      };
      window.addEventListener('scroll', () => {
        if (timer === null) timer = setTimeout(report, 250);
      }, { passive: true });
      window.addEventListener('pagehide', report);
    })();
    """
}
