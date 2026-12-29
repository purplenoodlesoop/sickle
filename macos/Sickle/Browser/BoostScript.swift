import Foundation
import WebKit

enum BoostScript {
    static let zapHandler = "sickleZap"
    static let loadHandler = "sickleBoosts"
    static let world = WKContentWorld.world(name: "sickle-boost")

    static let sensitiveCheck = """
    (document.querySelector(
      'input[type="password"], input[autocomplete^="cc-"], iframe[src*="checkout"]'
    ) !== null)
    """

    static func acceptable(_ selector: String) -> Bool {
        let trimmed = selector.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 400, !trimmed.contains("/*"),
              trimmed.rangeOfCharacter(from: .newlines) == nil
        else { return false }
        return trimmed.rangeOfCharacter(from: CharacterSet(charactersIn: "{};<>@\\")) == nil
    }

    static let loader = WKUserScript(
        source: """
        (async () => {
          const bundle = await window.webkit.messageHandlers.\(loadHandler).postMessage({});
          if (!bundle) return;
          if (bundle.css) {
            const inject = () => {
              const style = document.createElement('style');
              style.id = 'sickle-boost';
              style.textContent = bundle.css;
              (document.head || document.documentElement).appendChild(style);
            };
            if (document.head) inject(); else document.addEventListener('DOMContentLoaded', inject);
          }
          const execute = (script) => {
            try { new Function(script.source)(); } catch (error) { console.error(error); }
          };
          const open = bundle.scripts.filter(s => s.allowSensitive);
          const guarded = bundle.scripts.filter(s => !s.allowSensitive);
          const runOpen = () => open.forEach(execute);
          const runGuarded = () => { if (!\(sensitiveCheck)) guarded.forEach(execute); };
          if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', runOpen);
          } else {
            runOpen();
          }
          if (document.readyState === 'complete') {
            setTimeout(runGuarded, 300);
          } else {
            window.addEventListener('load', () => setTimeout(runGuarded, 300));
          }
        })();
        """,
        injectionTime: .atDocumentStart,
        forMainFrameOnly: true,
        in: world
    )

    static func bundle(for boosts: [BoostFiles]) -> [String: Any] {
        [
            "css": boosts.map(\.generatedCSS).filter { !$0.isEmpty }.joined(separator: "\n"),
            "scripts": boosts.filter { !$0.script.isEmpty }.map {
                ["source": $0.script, "allowSensitive": $0.manifest.allowScriptsOnSensitive]
            },
        ]
    }

    static func sources(for boosts: [BoostFiles]) -> [String] {
        let css = boosts.map(\.generatedCSS).filter { !$0.isEmpty }.joined(separator: "\n")
        return [css] + boosts.filter { !$0.script.isEmpty }.map {
            ($0.manifest.allowScriptsOnSensitive ? "open:" : "guarded:") + $0.script
        }
    }

    static let picker = """
    (() => {
      if (window.__sicklePicker) return;
      const box = document.createElement('div');
      box.style.cssText = 'position:fixed;pointer-events:none;border:2px solid #9B8CFF;'
        + 'background:rgba(155,140,255,.18);z-index:2147483647;transition:all 40ms';
      document.documentElement.appendChild(box);
      const selectorOf = (el) => {
        if (el.id) return '#' + CSS.escape(el.id);
        const parts = [];
        while (el && el.nodeType === 1 && parts.length < 5) {
          let part = el.tagName.toLowerCase();
          const classes = Array.from(el.classList).filter(c => !/\\d/.test(c)).slice(0, 2);
          if (classes.length) part += '.' + classes.map(CSS.escape).join('.');
          else if (el.parentElement) {
            const siblings = Array.from(el.parentElement.children)
              .filter(s => s.tagName === el.tagName);
            if (siblings.length > 1) part += ':nth-of-type(' + (siblings.indexOf(el) + 1) + ')';
          }
          parts.unshift(part);
          if (el.id) { parts[0] = '#' + CSS.escape(el.id); break; }
          el = el.parentElement;
        }
        return parts.join(' > ');
      };
      const move = (e) => {
        const r = e.target.getBoundingClientRect();
        box.style.left = r.left + 'px'; box.style.top = r.top + 'px';
        box.style.width = r.width + 'px'; box.style.height = r.height + 'px';
      };
      const stop = () => {
        document.removeEventListener('mousemove', move, true);
        document.removeEventListener('click', click, true);
        document.removeEventListener('keydown', key, true);
        box.remove();
        window.__sicklePicker = false;
      };
      const post = (body) => window.webkit.messageHandlers.\(zapHandler).postMessage(body);
      const click = (e) => {
        e.preventDefault(); e.stopPropagation();
        const selector = selectorOf(e.target);
        post(CSS.supports('selector(' + selector + ')') ? { selector } : { cancel: true });
        stop();
      };
      const key = (e) => {
        if (e.key === 'Escape') { e.preventDefault(); stop(); post({ cancel: true }); }
      };
      document.addEventListener('mousemove', move, true);
      document.addEventListener('click', click, true);
      document.addEventListener('keydown', key, true);
      window.__sicklePicker = true;
    })();
    """
}
