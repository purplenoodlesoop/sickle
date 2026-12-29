import AppKit
import WebKit

extension BrowserWindowController: WKWebExtensionWindow {
    var extensionTabs: [TabHost] {
        guard let space else { return [] }
        let favorites = space.isPrivate ? [] : context.store.state.favorites.map(\.id)
        return (favorites + space.tabs.map(\.id)).compactMap { context.registry.host($0) }
    }

    var reportsToExtensions: Bool {
        space?.isPrivate != true
    }

    func tabs(for _: WKWebExtensionContext) -> [any WKWebExtensionTab] {
        extensionTabs
    }

    func activeTab(for _: WKWebExtensionContext) -> (any WKWebExtensionTab)? {
        selectedTab.flatMap { context.registry.host($0.id) }
    }

    func windowType(for _: WKWebExtensionContext) -> WKWebExtension.WindowType {
        .normal
    }

    func windowState(for _: WKWebExtensionContext) -> WKWebExtension.WindowState {
        guard let window else { return .normal }
        if window.styleMask.contains(.fullScreen) { return .fullscreen }
        if window.isMiniaturized { return .minimized }
        if window.isZoomed { return .maximized }
        return .normal
    }

    func setWindowState(
        _ state: WKWebExtension.WindowState,
        for context: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        guard let window else {
            completionHandler(nil)
            return
        }
        let current = windowState(for: context)
        if current == .fullscreen, state != .fullscreen {
            window.toggleFullScreen(nil)
        }
        switch state {
        case .minimized: window.miniaturize(nil)
        case .fullscreen: if current != .fullscreen { window.toggleFullScreen(nil) }
        case .maximized: if !window.isZoomed { window.zoom(nil) }
        case .normal: window.deminiaturize(nil)
        @unknown default: break
        }
        completionHandler(nil)
    }

    func isPrivate(for _: WKWebExtensionContext) -> Bool {
        space?.isPrivate ?? false
    }

    func screenFrame(for _: WKWebExtensionContext) -> CGRect {
        window?.screen?.frame ?? .zero
    }

    func frame(for _: WKWebExtensionContext) -> CGRect {
        window?.frame ?? .zero
    }

    func setFrame(
        _ frame: CGRect,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        window?.setFrame(frame, display: true)
        completionHandler(nil)
    }

    func focus(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        completionHandler(nil)
    }

    func close(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        window?.close()
        completionHandler(nil)
    }

    func reportActivation(previous: [TabID], next: [TabID]) {
        guard reportsToExtensions, let first = next.first, previous.first != first,
              let host = context.registry.host(first) else { return }
        let before = previous.first.flatMap { context.registry.host($0) }
        context.extensions.controller.didActivateTab(host, previousActiveTab: before)
        context.extensions.controller.didSelectTabs([host])
    }
}
