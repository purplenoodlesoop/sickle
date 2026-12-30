import WebKit

extension TabHost: WKNavigationDelegate {
    static let webSchemes: Set<String> = [
        "http", "https", "about", "blob", "data", "javascript", "file", "webkit-extension",
    ]

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction
    ) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url else { return .allow }
        if consumeTrustRequest(url) { return .cancel }
        if let scheme = url.scheme?.lowercased(), !Self.webSchemes.contains(scheme) {
            AppLinks.open(url, from: webView.url, in: webView.window, store: store)
            return .cancel
        }
        if navigationAction.shouldPerformDownload { return .download }
        let mainFrame = navigationAction.targetFrame?.isMainFrame ?? true
        if mainFrame, navigationAction.navigationType == .other,
           navigationGuard.overflows(at: Date())
        {
            NSLog("page: navigation loop stopped on %@", url.host() ?? "-")
            webView.loadSimulatedRequest(
                URLRequest(url: url),
                responseHTML: ErrorPage.html(for: NavigationGuard.error, url: url)
            )
            return .cancel
        }
        if mainFrame, url.host() != webView.url?.host() || webView.url == nil {
            applyBlocking(for: url)
        }
        guard navigationAction.navigationType == .linkActivated else { return .allow }
        if let background = Self.opensNewTab(navigationAction) {
            openLink(url, background: background)
            return .cancel
        }
        guard mainFrame, shouldPeek(url, from: webView.url) else { return .allow }
        NotificationCenter.default.post(name: .sicklePeek, object: url, userInfo: ["tab": id])
        return .cancel
    }

    func openLink(_ url: URL, background: Bool) {
        NotificationCenter.default.post(
            name: .sickleOpenLink,
            object: url,
            userInfo: ["tab": id, "background": background]
        )
    }

    nonisolated static func opensNewTab(_ action: WKNavigationAction) -> Bool? {
        let flags = action.modifierFlags
        if action.buttonNumber == 2 { return true }
        guard flags.contains(.command) else { return nil }
        return !flags.contains(.shift)
    }

    private func shouldPeek(_ url: URL, from current: URL?) -> Bool {
        guard let tier = store.state.tier(of: id) else { return false }
        let space = store.state.space(containing: id)
            ?? store.state.session.activeSpace.flatMap { store.state.space($0) }
        let scope = space?.peek ?? .pinned
        guard scope != .off, url.host() != current?.host() else { return false }
        return tier != .today || scope == .all
    }

    func webView(_: WKWebView, didStartProvisionalNavigation _: WKNavigation!) {
        Trace.mark("page load started  \(id.rawValue.prefix(6))")
    }

    func webView(_: WKWebView, didCommit _: WKNavigation!) {
        Trace.mark("page committed  \(id.rawValue.prefix(6))")
        revealOnce()
        pageReplaced()
    }

    func pageReplaced() {
        frameMedia = [:]
        translating = false
        typedFrames = []
        holdingInput = false
        stopZapPicker()
        guard media != .silent else { return }
        media = .silent
        mediaChanged(self)
    }

    func webView(_ webView: WKWebView, didFinish _: WKNavigation!) {
        Trace.mark("page finished  \(id.rawValue.prefix(6))")
        restorePendingScroll()
        guard let url = webView.url, url != URLGuess.blank, !isPrivate else { return }
        discoverIcon()
        store.dispatch(.history(.visited(url, title: webView.title ?? "", at: Date())))
    }
}
