import WebKit

extension TabHost {
    func webView(
        _: WKWebView,
        didFailProvisionalNavigation _: WKNavigation!,
        withError error: any Error
    ) {
        failed(error)
    }

    func webView(_: WKWebView, didFail _: WKNavigation!, withError error: any Error) {
        failed(error)
    }

    private func failed(_ error: any Error) {
        let failure = error as NSError
        NSLog(
            "page: load failed %@ %ld %@", failure.domain, failure.code,
            (failure.userInfo[NSURLErrorFailingURLErrorKey] as? URL)?.host() ?? "-"
        )
        guard !ErrorPage.ignores(failure) else { return }
        revealOnce()
        let failing = failure.userInfo[NSURLErrorFailingURLErrorKey] as? URL
            ?? webView.url ?? URLGuess.blank
        webView.loadSimulatedRequest(
            URLRequest(url: failing),
            responseHTML: ErrorPage.html(
                for: failure, url: failing, bypass: bypassLink(for: failure, url: failing)
            )
        )
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        let now = Date()
        crashes = crashes.filter { now.timeIntervalSince($0) < CrashGuard.window } + [now]
        NSLog(
            "page: web process lost on %@, %ld in the last minute",
            webView.url?.host() ?? "-", crashes.count
        )
        if CrashGuard.givesUp(after: crashes.count) {
            crashed = false
            let url = webView.url ?? URLGuess.blank
            webView.loadSimulatedRequest(
                URLRequest(url: url),
                responseHTML: ErrorPage.html(for: CrashGuard.error, url: url)
            )
            return
        }
        if webView.window != nil, !webView.isHidden {
            webView.reload()
        } else {
            crashed = true
        }
    }
}

/// A page whose web process keeps dying is not reloaded in a loop: each reload fetches the
/// page again, and a site that sees a burst of them can block the address it came from.
nonisolated enum CrashGuard {
    static let window: TimeInterval = 60
    static let limit = 2

    static func givesUp(after crashes: Int) -> Bool { crashes > limit }

    static let error = NSError(domain: "Sickle", code: 1, userInfo: [
        NSLocalizedDescriptionKey: "The page stopped working several times in a row, "
            + "so Sickle stopped reloading it.",
    ])
}

/// A page that navigates itself over and over, a redirect or reload loop, is stopped:
/// each round fetches the page again, and a burst of them can get the address blocked.
nonisolated struct NavigationGuard {
    static let window: TimeInterval = 10
    static let limit = 10
    private var recent: [Date] = []

    mutating func overflows(at now: Date) -> Bool {
        recent = recent.filter { now.timeIntervalSince($0) < Self.window } + [now]
        guard recent.count > Self.limit else { return false }
        recent = []
        return true
    }

    static let error = NSError(domain: "Sickle", code: 2, userInfo: [
        NSLocalizedDescriptionKey: "The page kept reloading itself, "
            + "so Sickle stopped it before the site saw a flood of requests.",
    ])
}
