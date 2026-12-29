import AppKit
import WebKit

final class PeekController {
    private unowned let window: BrowserWindowController
    private var host: TabHost?
    private var overlay: PeekOverlay?
    private var monitor: Any?

    init(window: BrowserWindowController) {
        self.window = window
    }

    var isShowing: Bool { overlay != nil }

    var webView: WKWebView? { host?.webView }

    func open(_ url: URL) {
        close()
        guard window.space?.isPrivate != true else { return }
        let host = window.context.registry.detached(url: url)
        self.host = host
        let overlay = PeekOverlay(webView: host.webView, actions: actions)
        guard let container = window.page.view.superview ?? window.page.view as NSView?
        else { return }
        overlay.frame = container.bounds
        overlay.autoresizingMask = [.width, .height]
        container.addSubview(overlay)
        overlay.appear()
        self.overlay = overlay
        window.window?.makeFirstResponder(host.webView)
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, event.keyCode == 53,
                  event.window === self.window.window else { return event }
            close()
            return nil
        }
    }

    func close() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        let leaving = overlay
        let page = host
        overlay = nil
        host = nil
        page?.webView.stopLoading()
        leaving?.disappear { leaving?.removeFromSuperview() }
        if let focused = window.page.focusedWebView {
            window.window?.makeFirstResponder(focused)
        }
    }

    private var actions: PeekOverlay.Actions {
        PeekOverlay.Actions(
            back: { [weak self] in self?.host?.webView.goBack() },
            forward: { [weak self] in self?.host?.webView.goForward() },
            openAsTab: { [weak self] in
                guard let self, let url = host?.webView.url else { return }
                window.context.open(url, in: window.spaceID)
                close()
            },
            openLittle: { [weak self] in
                guard let self, let url = host?.webView.url else { return }
                window.context.windows.openLittle(url, sourceApp: nil)
                close()
            },
            close: { [weak self] in self?.close() }
        )
    }
}

final class PeekOverlay: NSView {
    struct Actions {
        var back: () -> Void
        var forward: () -> Void
        var openAsTab: () -> Void
        var openLittle: () -> Void
        var close: () -> Void
    }

    private let actions: Actions
    private let card = NSView()
    static let appearDuration = 0.12
    static let leaveDuration = 0.08
    static let smallest = 0.96

    init(webView: WKWebView, actions: Actions) {
        self.actions = actions
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.withAlphaComponent(0.45).cgColor
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        card.layer?.cornerRadius = 12
        card.layer?.masksToBounds = true
        card.translatesAutoresizingMaskIntoConstraints = false
        let bar = makeBar()
        webView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(bar)
        card.addSubview(webView)
        addSubview(card)
        constrain(card: card, bar: bar, webView: webView)
    }

    private func makeBar() -> NSStackView {
        let bar = NSStackView()
        bar.orientation = .horizontal
        bar.spacing = 6
        bar.edgeInsets = NSEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        bar.addArrangedSubview(button("Back", symbol: "chevron.left", action: #selector(back)))
        bar.addArrangedSubview(button(
            "Forward",
            symbol: "chevron.right",
            action: #selector(forward)
        ))
        bar.addArrangedSubview(NSView())
        bar.addArrangedSubview(
            button("Open as tab", symbol: "plus.rectangle", action: #selector(openAsTab))
        )
        bar.addArrangedSubview(
            button("Little window", symbol: "macwindow", action: #selector(openLittle))
        )
        bar.addArrangedSubview(button("Close", symbol: "xmark", action: #selector(closePeek)))
        bar.translatesAutoresizingMaskIntoConstraints = false
        return bar
    }

    private func constrain(card: NSView, bar: NSView, webView: NSView) {
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
            card.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40),
            card.topAnchor.constraint(equalTo: topAnchor, constant: 48),
            card.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -40),
            bar.topAnchor.constraint(equalTo: card.topAnchor),
            bar.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            bar.heightAnchor.constraint(equalToConstant: 36),
            webView.topAnchor.constraint(equalTo: bar.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("PeekOverlay is created in code")
    }

    func appear() {
        layoutSubtreeIfNeeded()
        alphaValue = 0
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.appearDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            animator().alphaValue = 1
        }
        card.layer?.add(
            Motion.scaling(
                from: Self.smallest,
                to: 1,
                over: Self.appearDuration,
                in: card.bounds.size
            ),
            forKey: "appear"
        )
    }

    func disappear(then done: @escaping () -> Void) {
        card.layer?.add(
            Motion.scaling(
                from: 1,
                to: Self.smallest,
                over: Self.leaveDuration,
                in: card.bounds.size
            ),
            forKey: "leave"
        )
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = Self.leaveDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            animator().alphaValue = 0
        }, completionHandler: done)
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if subviews.first.map({ $0.frame.contains(point) }) == false {
            actions.close()
        }
    }

    private func button(_ title: String, symbol: String, action: Selector) -> NSButton {
        let button = NSButton(title: "", target: self, action: action)
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        button.toolTip = title
        button.bezelStyle = .accessoryBarAction
        button.controlSize = .small
        return button
    }

    @objc private func back() { actions.back() }
    @objc private func forward() { actions.forward() }
    @objc private func openAsTab() { actions.openAsTab() }
    @objc private func openLittle() { actions.openLittle() }
    @objc private func closePeek() { actions.close() }
}
