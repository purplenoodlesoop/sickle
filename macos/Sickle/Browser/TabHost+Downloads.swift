import WebKit

extension TabHost {
    func webView(
        _: WKWebView,
        decidePolicyFor navigationResponse: WKNavigationResponse
    ) async -> WKNavigationResponsePolicy {
        trust.note(navigationResponse.response)
        if Self.isAttachment(navigationResponse.response) { return .download }
        return navigationResponse.canShowMIMEType ? .allow : .download
    }

    nonisolated static func isAttachment(_ response: URLResponse) -> Bool {
        guard let value = (response as? HTTPURLResponse)?
            .value(forHTTPHeaderField: "Content-Disposition") else { return false }
        return value.trimmingCharacters(in: .whitespaces).lowercased().hasPrefix("attachment")
    }

    func webView(
        _ webView: WKWebView,
        navigationResponse: WKNavigationResponse,
        didBecome download: WKDownload
    ) {
        began(download, suggested: navigationResponse.response.suggestedFilename, in: webView)
    }

    func webView(
        _ webView: WKWebView,
        navigationAction _: WKNavigationAction,
        didBecome download: WKDownload
    ) {
        began(download, suggested: nil, in: webView)
    }

    @objc(_webView:contextMenuDidCreateDownload:)
    func webView(_: WKWebView, contextMenuDidCreateDownload download: WKDownload) {
        downloads.track(download, suggested: "download")
    }

    private func began(_ download: WKDownload, suggested: String?, in webView: WKWebView) {
        downloads.track(download, suggested: suggested ?? "download")
        let current = webView.backForwardList.currentItem
        if current == nil || current?.url == URLGuess.blank {
            store.dispatch(.tab(.remove(id)))
        }
    }
}
