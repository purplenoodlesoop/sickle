import AppKit
import FlutterMacOS
import WebKit

extension BrowserWindowController {
    func showSelected(of space: Space) {
        let next = space.selected.map { id in space.split(id)?.panes.map(\.id) ?? [id] } ?? []
        if next != shownTabs {
            for id in shownTabs where !next.contains(id) {
                guard let host = context.registry.host(id), host.audible, host.media.hasVideo,
                      context.pictureInPictureAllowed(id) else { continue }
                context.pictureInPicture.open(host)
            }
            for id in next where !shownTabs.contains(id) {
                context.pictureInPicture.shown(id)
            }
            reportActivation(previous: shownTabs, next: next)
            shownTabs = next
        }
        guard let selected = space.selected else {
            page.show(nil)
            return
        }
        if let split = space.split(selected) {
            let views = split.panes.compactMap { context.registry.host($0.id)?.webView }
            page.show(views, layout: split.layout, fractions: split.fractions)
            page.fractionsChanged = { [weak self] fractions in
                self?.context.store.dispatch(.split(.setFractions(split.id, fractions)))
            }
            window?.title = split.focusedPane?.displayTitle ?? "Sickle"
            return
        }
        guard let host = context.registry.host(selected) else {
            page.show(nil)
            return
        }
        page.show(host.webView)
        findBar.refresh()
        window?.title = context.store.state.tab(selected)?.displayTitle ?? "Sickle"
    }

    func windowDidChangeOcclusionState(_: Notification) { mediaVisibilityChanged() }
    func windowDidBecomeMain(_: Notification) { mediaVisibilityChanged() }
    func windowDidResignMain(_: Notification) { mediaVisibilityChanged() }

    var pageIsInFront: Bool {
        guard let window else { return false }
        let main = window.isMainWindow || NSApp.mainWindow is PipPanel || NSApp.mainWindow == nil
        return NSApp.isActive && main && window.occlusionState.contains(.visible)
    }

    func mediaVisibilityChanged() {
        let front = pageIsInFront
        for id in shownTabs {
            guard let host = context.registry.host(id) else { continue }
            if front {
                context.pictureInPicture.shown(id)
            } else if host.audible, host.media.hasVideo, context.pictureInPictureAllowed(id),
                      host.webView.fullscreenState == .notInFullscreen
            {
                context.pictureInPicture.open(host)
            }
        }
    }

    func paneClicked(at point: NSPoint) {
        guard let selected = space?.selected, let split = space?.split(selected) else { return }
        for pane in split.panes {
            guard let webView = context.registry.host(pane.id)?.webView,
                  webView.window != nil else { continue }
            let local = webView.convert(point, from: nil)
            if webView.bounds.contains(local), split.focused != pane.id {
                context.store.dispatch(.split(.focus(pane.id, at: Date())))
                return
            }
        }
    }
}

extension BrowserWindowController {
    func buildPanes() {
        let host = SidebarHostImpl(window: self)
        SidebarHostSetup.setUp(
            binaryMessenger: FlutterHost.shared.messenger, api: host,
            messageChannelSuffix: channelSuffix
        )
        self.host = host
        let pageItem = NSSplitViewItem(viewController: page)
        pageItem.minimumThickness = 400
        split.addSplitViewItem(pageItem)
    }

    func attachSidebar() {
        guard sidebarController == nil else { return }
        let flutter = sidebarView
        flutter.backgroundColor = .clear
        sidebarController = flutter
        let sidebar = NSSplitViewItem(viewController: flutter)
        sidebar.minimumThickness = 200
        sidebar.maximumThickness = 480
        sidebar.canCollapse = true
        sidebar.holdingPriority = NSLayoutConstraint.Priority(260)
        sidebarItem = sidebar
        split.insertSplitViewItem(sidebar, at: 0)
        push()
    }
}
