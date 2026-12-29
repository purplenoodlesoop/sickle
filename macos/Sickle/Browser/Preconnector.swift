import WebKit

@MainActor
final class Preconnector {
    static let shared = Preconnector()
    static let interval: TimeInterval = 30
    private var warmed: [String: Date] = [:]

    func warm(_ url: URL, via webView: WKWebView?) {
        guard let webView, let scheme = url.scheme, scheme.hasPrefix("http"),
              let host = url.host() else { return }
        let origin = "\(scheme)://\(host)\(url.port.map { ":\($0)" } ?? "")"
        let now = Date()
        if let last = warmed[origin], now.timeIntervalSince(last) < Self.interval { return }
        warmed[origin] = now
        let selector = NSSelectorFromString("_preconnectToServer:")
        guard webView.responds(to: selector), let server = URL(string: origin + "/") else { return }
        webView.perform(selector, with: server)
        #if DEBUG
            NSLog("snapshot: preconnect %@", origin)
        #endif
    }
}
