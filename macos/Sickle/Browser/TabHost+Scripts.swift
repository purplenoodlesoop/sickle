import WebKit

enum PageScripts {
    static let world = WKContentWorld.world(name: "sickle")

    static func script(
        _ source: String,
        at time: WKUserScriptInjectionTime,
        mainFrameOnly: Bool
    ) -> WKUserScript {
        WKUserScript(
            source: source, injectionTime: time, forMainFrameOnly: mainFrameOnly, in: world
        )
    }
}

extension TabHost {
    func translate() {
        translating = true
        webView.evaluateJavaScript(TranslateScript.collect, in: nil, in: PageScripts.world)
    }

    func showOriginal() {
        translating = false
        webView.evaluateJavaScript(TranslateScript.restore, in: nil, in: PageScripts.world)
    }

    func applyTranslation(start: Int, texts: [String]) {
        webView.evaluateJavaScript(
            TranslateScript.apply(start: start, texts: texts), in: nil, in: PageScripts.world
        )
    }

    func startZapPicker() {
        guard !zapping else { return }
        zapping = true
        webView.configuration.userContentController.add(
            ScriptMessageProxy(self), contentWorld: BoostScript.world, name: BoostScript.zapHandler
        )
        webView.evaluateJavaScript(BoostScript.picker, in: nil, in: BoostScript.world)
    }

    func stopZapPicker() {
        guard zapping else { return }
        zapping = false
        webView.configuration.userContentController.removeScriptMessageHandler(
            forName: BoostScript.zapHandler, contentWorld: BoostScript.world
        )
    }

    func control(_ action: String) {
        let script = MediaScript.control(action)
        guard !script.isEmpty else { return }
        webView.evaluateJavaScript(script, in: nil, in: PageScripts.world)
    }

    func detectLocale() async -> Locale? {
        let script = "document.documentElement.lang || navigator.language || ''"
        let value = try? await webView.evaluateJavaScript(script, in: nil, contentWorld: .page)
        guard let text = value as? String, !text.isEmpty else { return nil }
        return Locale(identifier: text)
    }
}
