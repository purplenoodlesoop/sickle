import AppKit
import WebKit

extension BrowserWindowController {
    func showFind() {
        let bar = findBar
        if bar.superview == nil, let container = page.view.superview ?? window?.contentView {
            bar.target = { [weak self] in self?.page.focusedWebView }
            bar.closed = { [weak self] in _ = self?.hideFind() }
            container.addSubview(bar)
            bar.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                bar.topAnchor.constraint(equalTo: page.view.topAnchor, constant: 16),
                bar.trailingAnchor.constraint(equalTo: page.view.trailingAnchor, constant: -24),
            ])
            bar.isHidden = true
        }
        if bar.isHidden {
            bar.isHidden = false
            bar.alphaValue = 0
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.14
                context.timingFunction = Motion.out
                bar.animator().alphaValue = 1
            }
            if !bar.query.isEmpty { bar.rerun() }
        }
        bar.focus()
    }

    /// ⌘G and ⇧⌘G step through the matches, opening the bar on the last query if it
    /// was closed.
    func findAgain(backwards: Bool) {
        guard !findBar.query.isEmpty else { return showFind() }
        if findBar.superview == nil || findBar.isHidden { showFind() }
        backwards ? findBar.previous() : findBar.next()
    }

    /// ⌘E searches for the page's selected text.
    func findSelection() {
        guard let webView = page.focusedWebView else { return }
        webView.evaluateJavaScript(
            "String(window.getSelection() || '')", in: nil, in: PageScripts.world
        ) { [weak self] result in
            guard let self, case let .success(value) = result,
                  let text = value as? String, !text.isEmpty else { return }
            if findBar.superview == nil || findBar.isHidden { showFind() }
            findBar.use(String(text.prefix(200)))
        }
    }

    @discardableResult
    func hideFind() -> Bool {
        guard findBar.superview != nil, !findBar.isHidden else { return false }
        findBar.clear()
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.1
            context.timingFunction = Motion.in
            findBar.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            guard let bar = self?.findBar, bar.alphaValue == 0 else { return }
            bar.isHidden = true
        })
        if let webView = page.focusedWebView {
            window?.makeFirstResponder(webView)
        }
        return true
    }
}
