import AppKit
import WebKit

final class LittleWindowController: NSWindowController, NSWindowDelegate {
    let context: AppContext
    let host: TabHost
    let madeByExtension: Bool
    private let sourceApp: String?
    private let chrome: LittleChrome
    private var observers: [NSKeyValueObservation] = []

    init(
        url: URL?,
        sourceApp: String?,
        context: AppContext,
        popup: TabHost? = nil,
        forExtensions: Bool = false
    ) {
        self.context = context
        self.sourceApp = sourceApp
        madeByExtension = forExtensions
        host = popup ?? context.registry.detached(
            url: url ?? URLGuess.blank,
            forExtensions: forExtensions
        )
        Trace.mark("little web view made")
        chrome = LittleChrome(webView: host.webView)
        let window = Self.makePanel()
        super.init(window: window)
        window.delegate = self
        chrome.actions = actions
        window.contentView = chrome
        window.initialFirstResponder = host.webView
        window.center()
        window.setFrameAutosaveName("Sickle.Little")
        observe()
        host.popup = { [weak self] configuration, _ in
            self?.context.windows.openLittle(
                popup: configuration,
                sourceApp: sourceApp,
                topLeft: self?.topLeft
            )
        }
        host.closedByPage = { [weak self] in self?.close() }
        if forExtensions {
            host.hostingLittle = { [weak self] _ in self }
        }
    }

    private static func makePanel() -> LittlePanel {
        let window = LittlePanel(
            contentRect: NSRect(x: 0, y: 0, width: 960, height: 680),
            styleMask: [
                .titled, .closable, .miniaturizable, .resizable, .fullSizeContentView,
                .nonactivatingPanel,
            ],
            backing: .buffered,
            defer: false
        )
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.minSize = NSSize(width: 480, height: 320)
        window.isReleasedWhenClosed = false
        window.isFloatingPanel = true
        window.becomesKeyOnlyIfNeeded = false
        window.level = .floating
        window.hidesOnDeactivate = false
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        return window
    }

    func arrive() {
        guard let window, let content = window.contentView else { return }
        content.wantsLayer = true
        window.alphaValue = 0
        NSAnimationContext.runAnimationGroup { context in
            context.duration = PeekOverlay.appearDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            window.animator().alphaValue = 1
        }
        content.layer?.add(
            Motion.scaling(
                from: PeekOverlay.smallest, to: 1, over: PeekOverlay.appearDuration,
                in: content.bounds.size, anchor: CGPoint(x: 0, y: 1)
            ),
            forKey: "arrive"
        )
    }

    private var topLeft: NSPoint? {
        window.map { NSPoint(x: $0.frame.minX, y: $0.frame.maxY) }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("LittleWindowController is created in code")
    }

    private func observe() {
        let update: (WKWebView, Any) -> Void = { [weak self] webView, _ in
            MainActor.assumeIsolated {
                self?.chrome.show(
                    url: webView.url,
                    canGoBack: webView.canGoBack,
                    canGoForward: webView.canGoForward
                )
            }
        }
        observers = [
            host.webView.observe(\.url, options: [.initial]) { update($0, $1) },
            host.webView.observe(\.canGoBack) { update($0, $1) },
            host.webView.observe(\.canGoForward) { update($0, $1) },
        ]
    }

    private var actions: LittleChrome.Actions {
        LittleChrome.Actions(
            back: { [weak self] in self?.host.webView.goBack() },
            forward: { [weak self] in self?.host.webView.goForward() },
            openBar: { [weak self] in
                self?.openCommandBar(query: self?.host.webView.url?.absoluteString)
            },
            spaces: { [weak self] in
                self?.context.store.state.liveSpaces.map { ($0.id, $0.name) } ?? []
            },
            moveToMain: { [weak self] space in self?.moveToMain(space) },
            close: { [weak self] in self?.close() }
        )
    }

    var isBlank: Bool {
        host.webView.url.map { $0 == URLGuess.blank } ?? true
    }

    func place(topLeftAt point: NSPoint) {
        guard let window else { return }
        let screen = NSScreen.screens.first { $0.frame.contains(point) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? window.frame
        var frame = window.frame
        frame.origin = NSPoint(x: point.x, y: point.y - frame.height)
        frame.origin.x = min(
            max(frame.minX, visible.minX),
            max(visible.minX, visible.maxX - frame.width)
        )
        frame.origin.y = min(
            max(frame.minY, visible.minY),
            max(visible.minY, visible.maxY - frame.height)
        )
        window.setFrame(frame, display: false)
    }

    func load(_ url: URL) {
        host.webView.open(url)
        window?.makeFirstResponder(host.webView)
    }

    func openCommandBar(query: String?) {
        if context.windows.standard == nil {
            context.windows.restore(showing: false)
        }
        guard let main = context.windows.standard else { return }
        context.overlay.openCommandBar(
            over: self,
            host: main.host,
            space: main.spaceID,
            query: query
        )
    }

    func overlayDetached() {
        if isBlank { close() }
    }

    private func moveToMain(_ space: SpaceID?) {
        guard let url = host.webView.url, !isBlank else { return }
        if let space {
            context.open(url, in: space)
            context.windows.reveal(space)
        } else {
            context.openRouted(url, sourceApp: sourceApp, allowLittle: false)
        }
        close()
        NSApp.activate()
        let target = space.flatMap { context.windows.controller(for: $0) } ?? context.windows
            .standard
        target?.showWindow(nil)
        target?.window?.makeKeyAndOrderFront(nil)
    }

    private func copyURL() {
        guard let url = host.webView.url, !isBlank else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(url.absoluteString, forType: .string)
    }

    func perform(_ command: Command) -> Bool {
        switch command {
        case .commandBar: openCommandBar(query: isBlank ? nil : host.webView.url?.absoluteString)
        case .newTab: openCommandBar(query: nil)
        case .back: host.webView.goBack()
        case .forward: host.webView.goForward()
        case .reload: host.webView.reload()
        case .hardReload: host.webView.reloadFromOrigin()
        case .closeTab: close()
        case .copyLink: copyURL()
        case .zoomIn: host.webView.pageZoom = min(host.webView.pageZoom + 0.1, 3)
        case .zoomOut: host.webView.pageZoom = max(host.webView.pageZoom - 0.1, 0.3)
        case .zoomReset: host.webView.pageZoom = 1
        default: return false
        }
        return true
    }

    func windowWillClose(_: Notification) {
        host.webView.stopLoading()
        context.windows.littleClosed(self)
    }
}

final class LittlePanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
