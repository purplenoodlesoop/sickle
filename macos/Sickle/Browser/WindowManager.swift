import AppKit
import WebKit

final class WindowManager {
    private(set) var controllers: [BrowserWindowController] = []
    private(set) var little: [LittleWindowController] = []
    weak var active: BrowserWindowController?
    private var context: AppContext?

    func attach(_ context: AppContext) {
        self.context = context
    }

    func restore(showing: Bool = true) {
        guard let context else { return }
        let state = context.store.state
        let spaces = state.session.openSpaces
            .filter { id in state.liveSpaces.contains { $0.id == id } }
        let active = state.session.activeSpace
            .flatMap { id in state.liveSpaces.first { $0.id == id } }
        let fallback = active ?? state.liveSpaces.first
        let toOpen = spaces.isEmpty ? fallback.map { [$0.id] } ?? [] : spaces
        for id in toOpen {
            open(id, showing: showing)
        }
        guard showing, let activeID = state.session.activeSpace,
              let controller = controller(for: activeID) else { return }
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
    }

    func controller(for space: SpaceID) -> BrowserWindowController? {
        controllers.first { $0.spaceID == space }
    }

    @discardableResult
    func open(_ space: SpaceID, showing: Bool = true) -> BrowserWindowController? {
        guard let context, context.store.state.space(space) != nil else { return nil }
        if let existing = controller(for: space) {
            if showing {
                existing.showWindow(nil)
                existing.window?.makeKeyAndOrderFront(nil)
            }
            return existing
        }
        let controller = BrowserWindowController(space: space, context: context)
        controllers.append(controller)
        if controller.reportsToExtensions {
            context.extensions.controller.didOpenWindow(controller)
        }
        if showing { controller.showWindow(nil) }
        context.store.dispatch(.space(.show(space)))
        return controller
    }

    func show(_ space: SpaceID, in window: BrowserWindowController) {
        guard let context, window.spaceID != space,
              context.store.state.space(space) != nil else { return }
        if let other = controller(for: space), other !== window {
            other.showWindow(nil)
            other.window?.makeKeyAndOrderFront(nil)
            return
        }
        let previous = window.spaceID
        window.move(to: space)
        context.store.dispatch(.space(.replace(previous, with: space)))
    }

    @discardableResult
    func openLittle(
        _ url: URL?,
        sourceApp: String?,
        topLeft: NSPoint? = nil,
        forExtensions: Bool = false,
        focusing: Bool = true
    ) -> LittleWindowController? {
        guard let context else { return nil }
        Trace.beginUnlessRecent("little window  \(url?.host() ?? "blank")")
        let controller = LittleWindowController(
            url: url, sourceApp: sourceApp, context: context, forExtensions: forExtensions
        )
        Trace.mark("little controller made")
        little.append(controller)
        if let topLeft {
            controller.place(topLeftAt: topLeft)
        }
        if forExtensions {
            context.extensions.controller.didOpenWindow(controller)
        }
        if focusing {
            controller.showWindow(nil)
            controller.window?.makeKeyAndOrderFront(nil)
        } else {
            controller.window?.orderFrontRegardless()
        }
        controller.arrive()
        Trace.mark("little window shown")
        return controller
    }

    @discardableResult
    func openLittle(
        popup configuration: WKWebViewConfiguration,
        sourceApp: String?,
        topLeft: NSPoint?
    ) -> WKWebView? {
        guard let context else { return nil }
        let host = context.registry.detached(configuration: configuration)
        let controller = LittleWindowController(
            url: nil,
            sourceApp: sourceApp,
            context: context,
            popup: host
        )
        little.append(controller)
        if let topLeft {
            controller.place(topLeftAt: topLeft)
        }
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
        controller.arrive()
        return host.webView
    }

    func littleClosed(_ controller: LittleWindowController) {
        little.removeAll { $0 === controller }
        if controller.madeByExtension {
            context?.extensions.controller.didCloseWindow(controller)
        }
    }

    /// Opens a private Space in a window of its own once the core has made the Space
    /// and its first tab, so the window knows it is private from its first moment.
    func openPrivate(url: URL?) {
        guard let context else { return }
        let space = Space.incognito()
        let tab = Tab(url: url ?? URLGuess.home, at: Date())
        Task {
            context.store.dispatch(.space(.create(space)))
            await context.store.send(.tab(.open(tab, in: space.id, select: true)))
            open(space.id)
        }
    }

    var privateWindow: BrowserWindowController? {
        controllers.first { $0.space?.isPrivate == true }
    }

    func closed(_ controller: BrowserWindowController) {
        controllers.removeAll { $0 === controller }
        let space = controller.spaceID
        let wasPrivate = context?.store.state.space(space)?.isPrivate == true
        if !wasPrivate {
            context?.extensions.controller.didCloseWindow(controller)
        }
        context?.store.dispatch(.space(.hide(space)))
        if wasPrivate, let context {
            context.store.dispatch(.space(.remove(space)))
            context.registry.forgetPrivateStore(of: space)
        }
        if active === controller { active = controllers.last }
    }

    var keyLittle: LittleWindowController? {
        little.first { $0.window?.isKeyWindow ?? false }
    }

    func reveal(_ space: SpaceID) {
        if let shown = controller(for: space) {
            shown.showWindow(nil)
            shown.window?.makeKeyAndOrderFront(nil)
        } else if let window = standard {
            show(space, in: window)
            window.window?.makeKeyAndOrderFront(nil)
        } else {
            open(space)
        }
    }

    func focus(_ id: TabID, from window: BrowserWindowController) {
        guard let context else { return }
        let state = context.store.state
        if let target = state.space(containing: id), target.id != window.spaceID {
            if controller(for: target.id) != nil || target.isPrivate
                || window.space?.isPrivate == true
            {
                open(target.id)
            } else {
                show(target.id, in: window)
            }
        }
        context.store.dispatch(.tab(.select(id, at: Date())))
    }

    var current: BrowserWindowController? {
        active ?? controllers.first { $0.window?.isKeyWindow ?? false } ?? controllers.last
    }

    /// The browser window in front: the key one, the one a key panel is attached to,
    /// or else the frontmost on screen, so Control-Tab works whichever of Sickle's
    /// windows the user came back to.
    var frontmost: BrowserWindowController? {
        let key = NSApp.keyWindow
        let owner = controllers.first { $0.window === key || $0.window === key?.parent }
        if let owner { return owner }
        let order = NSApp.orderedWindows
        let rank = { (controller: BrowserWindowController) in
            controller.window.flatMap { order.firstIndex(of: $0) } ?? .max
        }
        return controllers.filter { $0.window?.isVisible ?? false }
            .min { rank($0) < rank($1) } ?? current
    }

    var standard: BrowserWindowController? {
        let open = controllers.filter { $0.space?.isPrivate != true }
        return open.first { $0 === active } ?? open.first { $0.window?.isKeyWindow ?? false }
            ?? open.last
    }
}

extension WindowManager {
    /// Whatever became of the window meanwhile: closed, in the Dock, or on another desktop.
    func comeForward() {
        NSApp.activate()
        guard let window = standard?.window else {
            restore()
            return
        }
        window.deminiaturize(nil)
        window.makeKeyAndOrderFront(nil)
    }
}
