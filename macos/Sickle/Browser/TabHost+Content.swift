import WebKit

extension TabHost {
    func applyBlocking(for url: URL) {
        let controller = webView.configuration.userContentController
        for list in appliedLists {
            controller.remove(list)
        }
        appliedLists = []
        guard store.state.settings.blocks(url) else { return }
        for list in filters?.compiled ?? [] {
            controller.add(list)
            appliedLists.append(list)
        }
    }

    func refreshBlocking() {
        applyBlocking(for: webView.url ?? URLGuess.blank)
    }

    func reapplyBlocking() {
        refreshBlocking()
        webView.reload()
    }

    func boostBundle(for url: URL?) -> [String: Any] {
        let matching = boosts?.matching(url ?? URLGuess.blank) ?? []
        appliedBoosts = BoostScript.sources(for: matching)
        return BoostScript.bundle(for: matching)
    }

    func reapplyBoosts() {
        guard let url = webView.url,
              BoostScript.sources(for: boosts?.matching(url) ?? []) != appliedBoosts
        else { return }
        webView.reload()
    }
}

extension TabHost: WKScriptMessageHandlerWithReply {
    func userContentController(
        _: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping @MainActor @Sendable (Any?, String?) -> Void
    ) {
        guard message.frameInfo.isMainFrame else {
            replyHandler(nil, "refused")
            return
        }
        switch message.name {
        case BoostScript.loadHandler:
            replyHandler(boostBundle(for: message.frameInfo.request.url ?? webView.url), nil)
        case StoreScript.handler:
            guard let host = message.frameInfo.request.url?.host(), StoreLink.hosts.contains(host),
                  let body = message.body as? [String: Any]
            else {
                replyHandler(nil, "refused")
                return
            }
            storeRequest(self, body) { replyHandler($0, nil) }
        default:
            replyHandler(nil, "refused")
        }
    }
}
