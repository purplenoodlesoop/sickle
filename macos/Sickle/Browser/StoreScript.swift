import Foundation
import WebKit

enum StoreScript {
    static let handler = "sickleStore"

    static let source = """
    (() => {
      const hosts = ['chromewebstore.google.com', 'chrome.google.com'];
      if (!hosts.includes(location.hostname)) return;
      const idOf = () => (location.pathname.match(/\\/detail\\/(?:[^/]+\\/)?([a-p]{32})/) || [])[1];
      const ask = (action, id) =>
        window.webkit.messageHandlers.\(handler).postMessage({ action, id });
      const label = (installed) => installed ? 'Remove from Sickle' : 'Add to Sickle';
      const style = 'background:#1a73e8;color:#fff;border:0;border-radius:24px;height:40px;' +
        'padding:0 24px;margin:0;font:500 14px "Google Sans",Roboto,sans-serif;cursor:pointer';
      let busy = false;
      const place = async () => {
        const id = idOf();
        if (!id) return;
        const target = [...document.querySelectorAll('button[disabled]')]
          .find((b) => /chrome/i.test(b.textContent));
        if (!target) return;
        target.style.display = 'none';
        const notes = document.querySelectorAll('header[role=banner] [role=dialog], section');
        for (const note of notes) {
          if (!note.querySelector('h1') && note.textContent.length < 400 &&
              /Chrome/.test(note.textContent)) note.style.display = 'none';
        }
        let button = document.getElementById('sickle-install');
        if (button && button.dataset.id === id && button.parentNode === target.parentNode) return;
        if (button) button.remove();
        button = document.createElement('button');
        button.id = 'sickle-install';
        button.dataset.id = id;
        button.setAttribute('style', style);
        button.textContent = 'Sickle…';
        target.parentNode.insertBefore(button, target);
        let installed = (await ask('state', id)).installed;
        button.textContent = label(installed);
        button.onclick = async () => {
          if (busy) return;
          busy = true;
          button.textContent = installed ? 'Removing…' : 'Installing…';
          const reply = await ask(installed ? 'remove' : 'install', id);
          if (reply.error) {
            button.textContent = reply.error;
            setTimeout(() => { button.textContent = label(installed); }, 4000);
          } else {
            installed = reply.installed;
            button.textContent = label(installed);
          }
          busy = false;
        };
      };
      let scheduled = false;
      const schedule = () => {
        if (scheduled) return;
        scheduled = true;
        requestAnimationFrame(() => { scheduled = false; place(); });
      };
      new MutationObserver(schedule).observe(document.documentElement, {
        childList: true, subtree: true,
      });
      schedule();
    })();
    """
}

final class ReplyMessageProxy: NSObject, WKScriptMessageHandlerWithReply {
    private weak var target: (any WKScriptMessageHandlerWithReply)?

    init(_ target: any WKScriptMessageHandlerWithReply) {
        self.target = target
    }

    func userContentController(
        _ controller: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping @MainActor @Sendable (Any?, String?) -> Void
    ) {
        guard let target else {
            replyHandler(nil, "gone")
            return
        }
        target.userContentController(controller, didReceive: message, replyHandler: replyHandler)
    }
}
