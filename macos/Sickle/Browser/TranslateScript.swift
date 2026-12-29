import Foundation

enum TranslateScript {
    static let handler = "sickleTranslate"
    static let batch = 120

    static let collect = """
    (() => {
      const skip = new Set([
        'SCRIPT', 'STYLE', 'NOSCRIPT', 'CODE', 'PRE', 'TEXTAREA', 'KBD', 'SVG', 'MATH'
      ]);
      const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, {
        acceptNode: (node) => {
          const value = node.nodeValue ? node.nodeValue.trim() : '';
          if (value.length < 2) return NodeFilter.FILTER_REJECT;
          let el = node.parentElement;
          while (el) {
            if (skip.has(el.tagName) || el.getAttribute('translate') === 'no')
              return NodeFilter.FILTER_REJECT;
            el = el.parentElement;
          }
          return NodeFilter.FILTER_ACCEPT;
        }
      });
      const nodes = [];
      while (walker.nextNode()) nodes.push(walker.currentNode);
      window.__sickleNodes = nodes;
      window.__sickleOriginal = window.__sickleOriginal || nodes.map(n => n.nodeValue);
      window.__sickleApply = (start, texts) => {
        texts.forEach((text, i) => {
          const n = nodes[start + i];
          if (!n) return;
          const original = window.__sickleOriginal[start + i] || '';
          const lead = (original.match(/^\\s*/) || [''])[0];
          const trail = (original.match(/\\s*$/) || [''])[0];
          n.nodeValue = lead + text.trim() + trail;
        });
      };
      window.__sickleRestore = () => {
        nodes.forEach((n, i) => {
          if (window.__sickleOriginal[i] !== undefined) n.nodeValue = window.__sickleOriginal[i];
        });
      };
      const texts = nodes.map(n => n.nodeValue);
      for (let i = 0; i < texts.length; i += \(batch)) {
        window.webkit.messageHandlers.\(handler).postMessage({
          start: i, texts: texts.slice(i, i + \(batch)), total: texts.length
        });
      }
      if (texts.length === 0) window.webkit.messageHandlers.\(
          handler
      ).postMessage({ start: 0, texts: [], total: 0 });
    })();
    """

    static func apply(start: Int, texts: [String]) -> String {
        let encoded = (try? JSONSerialization.data(withJSONObject: texts))
            .flatMap { String(bytes: $0, encoding: .utf8) } ?? "[]"
        return "window.__sickleApply && window.__sickleApply(\(start), \(encoded));"
    }

    static let restore = "window.__sickleRestore && window.__sickleRestore();"
}
