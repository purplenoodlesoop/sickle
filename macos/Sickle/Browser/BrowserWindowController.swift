import AppKit
import FlutterMacOS
import WebKit

final class BrowserWindowController: NSWindowController, NSWindowDelegate {
    private(set) var spaceID: SpaceID
    let context: AppContext
    let sidebarView = FlutterHost.shared.view(.sidebar)
    var channelSuffix: String { FlutterHost.suffix(of: sidebarView) }
    let page = PageContainer()
    let split = SeamlessSplitViewController()
    var sidebarItem: NSSplitViewItem?
    let client: SidebarClient
    var host: SidebarHostImpl!
    private var observation: UUID?
    private var pending: NativeSlices?
    private var sent: NativeSlices?
    private(set) var appliedTheme: SpaceTheme?
    var chromeApplied = false
    var panelOpen = false
    var sidebarAnimation: Timer?
    private var pushing = false
    private var refreshScheduled = false
    lazy var peek = PeekController(window: self)
    lazy var findBar = FindBar()
    private(set) lazy var toasts = ToastPresenter(in: window?.contentView ?? NSView())
    private var peekObserver: NSObjectProtocol?
    private var activityObservers: [NSObjectProtocol] = []
    var sidebarController: FlutterViewController?

    init(space: SpaceID, context: AppContext) {
        spaceID = space
        self.context = context
        client = SidebarClient(
            binaryMessenger: FlutterHost.shared.messenger,
            messageChannelSuffix: FlutterHost.suffix(of: sidebarView)
        )
        let window = BrowserWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1280, height: 820),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.minSize = NSSize(width: 720, height: 480)
        super.init(window: window)
        window.delegate = self
        window.contentViewController = split
        window.setContentSize(NSSize(width: 1280, height: 820))
        window.center()
        let isPrivate = context.store.state.space(space)?.isPrivate == true
        window.setFrameAutosaveName(isPrivate ? "Sickle.Private" : "Sickle.\(space.rawValue)")
        buildPanes()
        observe()
        refreshNow()
    }

    private func observe() {
        let context = context
        observation = context.store.observe { [weak self] _, _ in self?.refresh() }
        peekObserver = NotificationCenter.default.addObserver(
            forName: .sicklePeek, object: nil, queue: .main
        ) { [weak self] note in
            let url = note.object as? URL
            let tab = note.userInfo?["tab"] as? TabID
            MainActor.assumeIsolated {
                guard let self, let url, let tab, self.window?.isKeyWindow ?? false,
                      self.space?.tab(tab) != nil
                      || context.store.state.favorites.contains(where: { $0.id == tab })
                else { return }
                self.peek.open(url)
            }
        }
        let activity: [Notification.Name] = [
            NSApplication.didBecomeActiveNotification,
            NSApplication.didResignActiveNotification,
        ]
        activityObservers = activity.map {
            NotificationCenter.default.addObserver(
                forName: $0, object: NSApp, queue: .main
            ) { [weak self] _ in MainActor.assumeIsolated { self?.mediaVisibilityChanged() } }
        }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("BrowserWindowController is created in code")
    }

    override func showWindow(_ sender: Any?) {
        attachSidebar()
        super.showWindow(sender)
        let width = space?.sidebarWidth ?? context.store.state.settings.sidebarWidth
        split.splitView.setPosition(width, ofDividerAt: 0)
    }

    /// A window that was restored hidden gets its sidebar only now.
    func comeForward() {
        if sidebarController == nil { showWindow(nil) }
        window?.deminiaturize(nil)
        window?.makeKeyAndOrderFront(nil)
    }

    var space: Space? { context.store.state.space(spaceID) }

    var gradientLayer: CAGradientLayer? { split.splitView.layer as? CAGradientLayer }

    var selectedTab: Tab? {
        guard let selected = space?.selected else { return nil }
        if let split = space?.split(selected) { return split.focusedPane }
        return context.store.state.tab(selected)
    }

    func move(to space: SpaceID) {
        spaceID = space
        window?.setFrameAutosaveName("Sickle.\(space.rawValue)")
        refresh()
    }

    func toggleSidebar() {
        context.overlay.hidePreview()
        sidebarItem?.animator().isCollapsed.toggle()
    }

    func dragWindow() {
        guard let event = NSApp.currentEvent else { return }
        window?.performDrag(with: event)
    }

    func focusCommandBar(query: String? = nil) {
        context.overlay.openCommandBar(in: self, query: query)
    }

    func refresh() {
        guard !refreshScheduled else { return }
        refreshScheduled = true
        Task { [weak self] in self?.refreshNow() }
    }

    func refreshNow() {
        refreshScheduled = false
        guard let space else { return }
        if !chromeApplied || appliedTheme != space.theme {
            applyChrome(space.theme)
            appliedTheme = space.theme
            chromeApplied = gradientLayer != nil
        }
        showSelected(of: space)
        pending = NativeSlices(
            space: spaceID,
            downloads: context.downloads.views,
            extensions: space.isPrivate ? [] : context.extensions.views()
        )
        push()
    }

    var shownTabs: [TabID] = []
    var growing: TabID?

    func push() {
        guard !pushing, sidebarController != nil else { return }
        pushing = true
        Task {
            var delay = 100
            while let next = pending {
                pending = nil
                do {
                    try await send(next, with: client)
                } catch {
                    pending = pending ?? next
                    try? await Task.sleep(for: .milliseconds(delay))
                    delay = min(delay * 2, 2000)
                }
            }
            pushing = false
        }
    }

    private func send(_ next: NativeSlices, with client: SidebarClient) async throws {
        if sent?.space != next.space {
            try await client.windowShows(spaceId: next.space.rawValue)
            context.overlay.follow(self)
        }
        if sent?.downloads != next.downloads {
            try await client.renderDownloads(downloads: next.downloads)
        }
        if sent?.extensions != next.extensions {
            try await client.renderExtensions(extensions: next.extensions)
        }
        sent = next
    }

    func windowDidBecomeKey(_: Notification) {
        context.store.dispatch(.space(.activate(spaceID)))
        context.windows.active = self
        if reportsToExtensions {
            context.extensions.controller.didFocusWindow(self)
        }
    }

    func windowWillClose(_: Notification) {
        context.overlay.detached(from: self)
        if let observation { context.store.forget(observation) }
        if let peekObserver { NotificationCenter.default.removeObserver(peekObserver) }
        activityObservers.forEach(NotificationCenter.default.removeObserver)
        peek.close()
        context.windows.closed(self)
        SidebarHostSetup.setUp(
            binaryMessenger: FlutterHost.shared.messenger, api: nil,
            messageChannelSuffix: channelSuffix
        )
        FlutterHost.shared.forget(sidebarView)
    }
}

/// What a window's sidebar still takes from the Mac app rather than the core: the Space
/// it shows, the downloads and the extensions.
nonisolated struct NativeSlices: Equatable {
    var space: SpaceID
    var downloads: [DownloadView]
    var extensions: [ExtensionView]
}

/// Escape that nothing in Sickle or the page used reaches the window as cancelOperation,
/// which AppKit answers by leaving full screen; a page view passes it up as a command
/// the window performs itself, without calling cancelOperation. A browser window keeps
/// its full screen either way.
final class BrowserWindow: NSWindow {
    override func cancelOperation(_: Any?) {}

    override func doCommand(by selector: Selector) {
        guard selector != #selector(cancelOperation(_:)) else { return }
        super.doCommand(by: selector)
    }
}
