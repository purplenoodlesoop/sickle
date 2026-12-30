import AppKit
import WebKit

extension TabHost: WKUIDelegate {
    func webView(
        _: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures _: WKWindowFeatures
    ) -> WKWebView? {
        popup?(configuration, navigationAction.request.url)
    }

    func webViewDidClose(_: WKWebView) {
        closedByPage()
    }

    @objc(_webView:getWindowFrameWithCompletionHandler:)
    func webView(_ webView: WKWebView, getWindowFrame completion: @escaping (CGRect) -> Void) {
        completion(webView.window?.frame ?? .zero)
    }

    @objc(_webView:mouseDidMoveOverElement:withFlags:userInfo:)
    func webView(
        _: WKWebView,
        mouseDidMoveOverElement element: AnyObject?,
        withFlags _: NSEvent.ModifierFlags,
        userInfo _: Any?
    ) {
        let link = element?.value(forKey: "absoluteLinkURL") as? URL
        linkHovered(self, link)
    }
}

extension Notification.Name {
    static let sickleOpenLink = Notification.Name("app.sickle.openLink")
    static let sicklePeek = Notification.Name("app.sickle.peek")
}

extension TabHost: WKScriptMessageHandler {
    func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
        switch message.name {
        case TranslateScript.handler:
            guard translating, let body = message.body as? [String: Any] else { return }
            translationBatch(
                self, body["start"] as? Int ?? 0, body["texts"] as? [String] ?? [],
                body["total"] as? Int ?? 0
            )
        case BoostScript.zapHandler:
            guard zapping, message.frameInfo.isMainFrame else { return }
            stopZapPicker()
            if let selector = (message.body as? [String: Any])?["selector"] as? String,
               BoostScript.acceptable(selector)
            {
                zapped(self, selector)
            }
        case ScrollScript.handler:
            if let y = message.body as? Double { scrollY = y }
        case SignInScript.handler:
            signIn?.reported(message, by: self)
        case FormScript.handler:
            formReported(message.body)
        case MediaScript.handler:
            if let progress = (message.body as? [String: Any])?["progress"] as? [String: Any] {
                progressReported(self, TabHost.Playback(progress))
            } else if let state = MediaState(message: message.body) {
                mediaReported(state, message.frameInfo)
            }
        default:
            break
        }
    }

    private func formReported(_ body: Any) {
        guard let body = body as? [String: Any], let frame = body["frame"] as? String,
              let dirty = body["dirty"] as? Bool else { return }
        if dirty { typedFrames.insert(frame) } else { typedFrames.remove(frame) }
        holdingInput = !typedFrames.isEmpty
    }

    private func mediaReported(_ state: MediaState, _ frame: WKFrameInfo) {
        let key = frame.isMainFrame ? "main" : frame.request.url?.absoluteString ?? "frame"
        if frameMedia[key] == nil, frameMedia.count >= Self.frameLimit { return }
        frameMedia[key] = state
        let merged = MediaState.merged(frameMedia)
        guard merged != media else { return }
        var properties: WKWebExtension.TabChangedProperties = []
        if merged.playing != media.playing { properties.insert(.playingAudio) }
        if merged.muted != media.muted { properties.insert(.muted) }
        media = merged
        if !properties.isEmpty { tabChanged(self, properties) }
        mediaChanged(self)
    }
}

final class ScriptMessageProxy: NSObject, WKScriptMessageHandler {
    private weak var target: WKScriptMessageHandler?

    init(_ target: WKScriptMessageHandler) {
        self.target = target
    }

    func userContentController(
        _ controller: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        target?.userContentController(controller, didReceive: message)
    }
}

extension TabHost {
    func discoverIcon() {
        webView.evaluateJavaScript(IconScript.find, in: nil, in: PageScripts.world) { [weak self] in
            let declared = (try? $0.get()) as? String
            MainActor.assumeIsolated { self?.iconDiscovered(declared) }
        }
    }

    private func iconDiscovered(_ declared: String?) {
        let found = declared.flatMap(Self.iconURL)
        var candidates: [URL] = []
        for url in [found, Self.defaultIcon(of: webView.url)].compactMap(\.self)
            where !candidates.contains(url)
        {
            candidates.append(url)
        }
        iconFound(self, candidates)
    }

    nonisolated static func iconURL(_ text: String) -> URL? {
        guard !text.isEmpty, let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              ["http", "https", "data"].contains(scheme) else { return nil }
        return url
    }

    nonisolated static func defaultIcon(of url: URL?) -> URL? {
        guard let url, let scheme = url.scheme, let host = url.host(),
              scheme.hasPrefix("http") else { return nil }
        let port = url.port.map { ":\($0)" } ?? ""
        return URL(string: "\(scheme)://\(host)\(port)/favicon.ico")
    }
}
