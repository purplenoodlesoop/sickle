import AppKit
import FlutterMacOS

extension OverlayController {
    func openCommandBar(in window: BrowserWindowController, query: String?) {
        guard let parent = window.window else { return }
        Trace
            .beginUnlessRecent("command bar in window  active=\(NSApp.isActive) started=\(started)")
        start()
        attach(parent, host: window.host, owner: window, little: nil)
        barOpen = true
        hidePreview()
        let generation = nextGeneration()
        reveal { [self] in
            try? await client.openCommandBar(
                query: query,
                standalone: false,
                generation: generation
            )
            panel.makeKeyAndOrderFront(nil)
            panel.makeFirstResponder(flutter.view)
        }
        sync(with: window)
    }

    func openMenu(in window: BrowserWindowController, kind: String, id: String, rowTop: Double) {
        guard let parent = window.window else { return }
        start()
        attach(parent, host: window.host, owner: window, little: nil)
        barOpen = true
        hidePreview()
        let point = Self.previewPoint(
            sidebar: parent.convertToScreen(window.sidebarFrame),
            panel: panel.frame,
            rowTop: rowTop
        )
        let generation = nextGeneration()
        reveal { [self] in
            try? await client.openMenu(
                kind: kind,
                id: id,
                x: point.x,
                y: point.y,
                generation: generation
            )
            panel.makeKeyAndOrderFront(nil)
            panel.makeFirstResponder(flutter.view)
        }
        sync(with: window)
    }

    func openCommandBar(
        over little: LittleWindowController,
        host: SidebarHost,
        space: SpaceID?,
        query: String?
    ) {
        guard let parent = little.window else { return }
        Trace.beginUnlessRecent("command bar over little  started=\(started)")
        start()
        attach(parent, host: host, owner: nil, little: little)
        barOpen = true
        let generation = nextGeneration()
        reveal { [self] in
            try? await client.openCommandBar(
                query: query,
                standalone: false,
                generation: generation
            )
            panel.makeKeyAndOrderFront(nil)
            panel.makeFirstResponder(flutter.view)
        }
        show(space)
    }

    nonisolated static let standaloneSize = NSSize(width: 720, height: 520)

    func openCommandBar(standaloneWith host: SidebarHost, space: SpaceID?) {
        Trace.beginUnlessRecent("standalone bar  started=\(started)")
        start()
        if attachedTo != nil || attachedLittle != nil {
            detach()
        }
        let front = NSWorkspace.shared.frontmostApplication
        returnTo = front?.bundleIdentifier == Bundle.main.bundleIdentifier ? nil : front
        SidebarHostSetup.setUp(
            binaryMessenger: FlutterHost.shared.messenger, api: host,
            messageChannelSuffix: FlutterHost.suffix(of: flutter)
        )
        standalone = true
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary, .transient]
        panel.setFrame(Self.standaloneFrame(on: NSScreen.main), display: false)
        panel.ignoresMouseEvents = false
        barOpen = true
        let generation = nextGeneration()
        reveal { [self] in
            try? await client.openCommandBar(query: nil, standalone: true, generation: generation)
            panel.makeKeyAndOrderFront(nil)
            panel.makeFirstResponder(flutter.view)
        }
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate()
        Trace.mark("activate called")
        show(space)
    }

    func standaloneConsumed() {
        returnTo = nil
    }

    func dragPanel() {
        guard let event = NSApp.currentEvent else { return }
        panel.performDrag(with: event)
    }

    static let originKey = "Sickle.CommandBar.origin"

    static func standaloneFrame(on screen: NSScreen?) -> NSRect {
        let size = standaloneSize
        if let saved = UserDefaults.standard.string(forKey: originKey) {
            let frame = NSRect(origin: NSPointFromString(saved), size: size)
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(frame) }) {
                return frame
            }
        }
        return defaultStandaloneFrame(in: screen?.visibleFrame)
    }

    nonisolated static func defaultStandaloneFrame(in visible: NSRect?) -> NSRect {
        let visible = visible ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let size = standaloneSize
        return NSRect(
            x: visible.midX - size.width / 2,
            y: visible.maxY - 96 - size.height,
            width: size.width,
            height: size.height
        )
    }

    var standaloneTopLeft: NSPoint? {
        guard standalone else { return nil }
        return NSPoint(x: panel.frame.minX, y: panel.frame.maxY)
    }

    func windowDidMove(_: Notification) {
        guard standalone else { return }
        UserDefaults.standard.set(NSStringFromPoint(panel.frame.origin), forKey: Self.originKey)
    }

    func switcherStep(in window: BrowserWindowController, by step: Int) {
        start()
        let generation = switching ? generation : nextGeneration()
        switching = true
        attach(to: window)
        hidePreview()
        sync(with: window)
        let ready = forwarding
        Task {
            await ready?.value
            try? await client.switcherStep(step: Int64(step), generation: generation)
        }
    }

    func switcherClose() {
        guard switching else { return }
        Task { try? await client.switcherClose() }
    }

    func switcherCommit() {
        guard switching else { return }
        switching = false
        Task { try? await client.switcherCommit() }
    }

    func dismiss() {
        switching = false
        barOpen = false
        Task { try? await client.dismiss() }
        detach()
    }

    func detached(from window: BrowserWindowController) {
        guard attachedTo === window else { return }
        dismiss()
    }
}
