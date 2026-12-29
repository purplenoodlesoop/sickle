import AppKit
import FlutterMacOS

final class OverlayController: NSObject, NSWindowDelegate {
    let panel = OverlayPanel()
    lazy var flutter = FlutterHost.shared.view(.overlay)
    lazy var client = OverlayClient(
        binaryMessenger: FlutterHost.shared.messenger,
        messageChannelSuffix: FlutterHost.suffix(of: flutter)
    )
    private(set) weak var attachedTo: BrowserWindowController?
    private(set) weak var attachedLittle: LittleWindowController?
    var standalone = false
    var barOpen = false
    private var revealGeneration = 0
    private(set) var generation: Int64 = 0
    var returnTo: NSRunningApplication?
    var switching = false
    private(set) var started = false
    private(set) var previewing = false
    private(set) var shownSpace: SpaceID?
    var forwarding: Task<Void, Never>?

    override init() {
        super.init()
        panel.delegate = self
    }

    func start() {
        guard !started else { return }
        started = true
        flutter.backgroundColor = .clear
        panel.contentViewController = flutter
        Trace.mark("overlay view attached")
    }

    func follow(_ window: BrowserWindowController) {
        guard attachedTo === window else { return }
        show(window.spaceID)
    }

    /// Tells the overlay's view which Space it is drawn for; the view reads that Space
    /// from the core. Retried briefly while the view is still attaching.
    func show(_ space: SpaceID?) {
        guard started, let space, space != shownSpace else { return }
        shownSpace = space
        let earlier = forwarding
        forwarding = Task {
            await earlier?.value
            for _ in 0 ..< 40 {
                if await (try? client.showsSpace(spaceId: space.rawValue)) != nil { return }
                try? await Task.sleep(for: .milliseconds(50))
            }
            if shownSpace == space { shownSpace = nil }
        }
    }

    func preview(in window: BrowserWindowController, tab: TabID?, rowTop: Double) {
        guard let tab else {
            hidePreview()
            return
        }
        guard !barOpen else { return }
        start()
        if attachedTo !== window || !panel.isVisible {
            attach(to: window)
        }
        let point = Self.previewPoint(
            sidebar: window.window?.convertToScreen(window.sidebarFrame) ?? .zero,
            panel: panel.frame,
            rowTop: rowTop
        )
        previewing = true
        panel.ignoresMouseEvents = !panel.isKeyWindow
        Task { try? await client.previewTab(tabId: tab.rawValue, x: point.x, y: point.y) }
    }

    func hidePreview() {
        guard previewing else { return }
        previewing = false
        Task { try? await client.previewTab(tabId: nil, x: 0, y: 0) }
        if !panel.isKeyWindow, !switching, !barOpen {
            detach()
        }
    }

    nonisolated static func previewPoint(
        sidebar: NSRect,
        panel: NSRect,
        rowTop: Double
    ) -> CGPoint {
        CGPoint(
            x: sidebar.maxX + 6 - panel.minX,
            y: panel.maxY - (sidebar.maxY - rowTop)
        )
    }

    func attach(to window: BrowserWindowController) {
        guard let parent = window.window else { return }
        attach(parent, host: window.host, owner: window, little: nil)
        sync(with: window)
        reveal()
    }

    func attach(
        _ parent: NSWindow,
        host: SidebarHost,
        owner: BrowserWindowController?,
        little: LittleWindowController?
    ) {
        if attachedTo !== owner || attachedLittle !== little || (owner == nil && little == nil) {
            returnTo = nil
            detach()
            attachedTo = owner
            attachedLittle = little
            SidebarHostSetup.setUp(
                binaryMessenger: FlutterHost.shared.messenger, api: host,
                messageChannelSuffix: FlutterHost.suffix(of: flutter)
            )
            Trace.mark("host rebound")
        }
        standalone = false
        panel.level = parent.level
        panel.collectionBehavior = [.fullScreenAuxiliary, .transient]
        panel.setFrame(parent.frame, display: false)
        panel.ignoresMouseEvents = false
        if panel.parent !== parent {
            parent.addChildWindow(panel, ordered: .above)
        }
    }

    func reveal(after first: (() async -> Void)? = nil) {
        if !panel.isVisible {
            panel.alphaValue = 0
        }
        panel.orderFront(nil)
        Trace.mark("panel ordered front  wasVisible=\(panel.alphaValue == 1)")
        let shown = revealGeneration + 1
        revealGeneration = shown
        Task {
            await forwarding?.value
            await first?()
            Trace.mark("open delivered")
            try? await client.settle()
            Trace.mark("settle returned")
            guard revealGeneration == shown else { return }
            panel.alphaValue = 1
            Trace.mark("panel opaque")
        }
    }

    func sync(with window: BrowserWindowController) {
        show(window.spaceID)
    }

    func nextGeneration() -> Int64 {
        generation += 1
        return generation
    }

    func done(generation finished: Int64) {
        guard finished == generation else { return }
        detach()
    }

    func detach() {
        let parent = panel.parent
        let little = attachedLittle
        let wasKey = panel.isKeyWindow
        if standalone, let app = returnTo {
            NSApp.yieldActivation(to: app)
            app.activate()
        }
        returnTo = nil
        previewing = false
        attachedTo = nil
        attachedLittle = nil
        standalone = false
        barOpen = false
        parent?.removeChildWindow(panel)
        panel.orderOut(nil)
        panel.ignoresMouseEvents = false
        if wasKey, let parent, NSApp.isActive {
            parent.makeKey()
        }
        little?.overlayDetached()
    }

    func windowDidResignKey(_: Notification) {
        guard attachedTo != nil, !switching else { return }
        dismiss()
    }
}
