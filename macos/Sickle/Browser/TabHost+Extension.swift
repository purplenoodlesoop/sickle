import AppKit
import WebKit

extension TabHost: WKWebExtensionTab {
    func window(for _: WKWebExtensionContext) -> (any WKWebExtensionWindow)? {
        extensionWindow(self) ?? hostingLittle(self)
    }

    var extensionMenuItems: [NSMenuItem] {
        let contexts = webView.configuration.webExtensionController?.extensionContexts ?? []
        return contexts
            .sorted { ($0.webExtension.displayName ?? "") < ($1.webExtension.displayName ?? "") }
            .flatMap { $0.menuItems(for: self) }
    }

    func indexInWindow(for context: WKWebExtensionContext) -> UInt {
        let tabs = extensionWindow(self)?.tabs(for: context) ?? []
        return UInt(tabs.firstIndex { ($0 as AnyObject) === self } ?? 0)
    }

    func webView(for _: WKWebExtensionContext) -> WKWebView? {
        webView
    }

    func title(for _: WKWebExtensionContext) -> String? {
        store.state.tab(id)?.displayTitle ?? webView.title
    }

    func isPinned(for _: WKWebExtensionContext) -> Bool {
        store.state.favorites.contains { $0.id == id }
            || store.state.space(containing: id)?.pinned.contains(tab: id) == true
    }

    func setPinned(
        _ pinned: Bool,
        for context: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        guard pinned != isPinned(for: context) else { return completionHandler(nil) }
        let action: Action = if store.state.tier(of: id) == .favorites,
                                let space = extensionWindow(self)?.spaceID
        {
            .tab(.toggleFavorite(id, into: space))
        } else {
            .tab(.togglePin(id))
        }
        Task {
            await store.send(action)
            completionHandler(nil)
        }
    }

    func isPlayingAudio(for _: WKWebExtensionContext) -> Bool {
        audible
    }

    func parentTab(for _: WKWebExtensionContext) -> (any WKWebExtensionTab)? {
        opener
    }

    func setParentTab(
        _: (any WKWebExtensionTab)?,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        completionHandler(nil)
    }

    func duplicate(
        using configuration: WKWebExtension.TabConfiguration,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any WKWebExtensionTab)?, (any Error)?) -> Void
    ) {
        Task {
            await completionHandler(duplicateRequested(self, configuration.shouldBeActive), nil)
        }
    }

    func detectWebpageLocale(
        for _: WKWebExtensionContext,
        completionHandler: @escaping (Locale?, (any Error)?) -> Void
    ) {
        Task { await completionHandler(detectLocale(), nil) }
    }

    func isMuted(for _: WKWebExtensionContext) -> Bool {
        media.muted
    }

    func setMuted(
        _ muted: Bool,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        if muted != media.muted {
            control("mute")
        }
        completionHandler(nil)
    }

    func size(for _: WKWebExtensionContext) -> CGSize {
        webView.bounds.size
    }

    func zoomFactor(for _: WKWebExtensionContext) -> Double {
        webView.pageZoom
    }

    func setZoomFactor(
        _ factor: Double,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        setZoom(factor)
        completionHandler(nil)
    }

    func url(for _: WKWebExtensionContext) -> URL? {
        webView.url ?? store.state.tab(id)?.url
    }

    func isLoadingComplete(for _: WKWebExtensionContext) -> Bool {
        !loading
    }

    func loadURL(
        _ url: URL,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        load(url)
        completionHandler(nil)
    }

    func reload(
        fromOrigin: Bool,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        if fromOrigin {
            webView.reloadFromOrigin()
        } else {
            webView.reload()
        }
        completionHandler(nil)
    }

    func goBack(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        webView.goBack()
        completionHandler(nil)
    }

    func goForward(
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        webView.goForward()
        completionHandler(nil)
    }

    func activate(
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        activateRequested(self)
        completionHandler(nil)
    }

    func isSelected(for _: WKWebExtensionContext) -> Bool {
        guard let space = store.state.space(containing: id), let selected = space.selected
        else { return hostingLittle(self) != nil || extensionWindow(self)?.selectedTab?.id == id }
        return selected == id || space.split(selected)?.focused == id
    }

    func close(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        closeRequested(self)
        completionHandler(nil)
    }

    func shouldGrantPermissionsOnUserGesture(for _: WKWebExtensionContext) -> Bool {
        true
    }

    func takeSnapshot(
        using configuration: WKSnapshotConfiguration,
        for _: WKWebExtensionContext,
        completionHandler: @escaping (NSImage?, (any Error)?) -> Void
    ) {
        webView.takeSnapshot(with: configuration, completionHandler: completionHandler)
    }
}
