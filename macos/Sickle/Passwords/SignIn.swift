import AppKit
import WebKit

/// Offers a sign-in's user names at its field and fills in the one that is picked. Neither a name
/// nor
/// a password is kept here longer than the offer is open.
final class SignIn {
    private let apps: PasswordApps
    private let trust: SessionTrust
    private var open: Open? {
        didSet { if (open == nil) != (oldValue == nil) { changed() } }
    }

    var changed: () -> Void = {}

    /// From the moment an app is asked until its answer is typed, its unlocking included.
    var isBusy: Bool { open != nil }

    private var panel: OfferPanel?
    private var hinted = false

    private struct Open {
        weak var host: TabHost?
        var place: SignInPlace
        var field: SignInField
        var frame: WKFrameInfo
        var picked = false
    }

    init(apps: PasswordApps, trust: SessionTrust) {
        self.apps = apps
        self.trust = trust
    }

    func reported(_ message: WKScriptMessage, by host: TabHost) {
        guard let body = message.body as? [String: Any] else { return }
        if let token = body["gone"] as? String {
            if open?.field.token == token { close() }
            return
        }
        if let token = body["left"] as? String {
            if open?.field.token == token, open?.picked == false { close() }
            return
        }
        guard open?.picked != true, let field = SignInField(body),
              let page = host.webView as? PageView, page.wasJustUsed, page.isInFront,
              let place = place(of: message.frameInfo, in: page) else { return }
        close()
        open = Open(host: host, place: place, field: field, frame: message.frameInfo)
        Task { await offer(field.token, at: page) }
    }

    func close() {
        panel?.dismiss()
        panel = nil
        open = nil
        apps.rest()
    }

    func closeOffer(of host: TabHost) {
        if open?.host === host { close() }
    }

    private func place(of frame: WKFrameInfo, in page: WKWebView) -> SignInPlace? {
        let origin = frame.securityOrigin
        if frame.isMainFrame, page.url?.host()?.lowercased() != origin.host.lowercased() {
            return nil
        }
        return SignInPlace(
            scheme: origin.protocol, host: origin.host, port: origin.port, page: page.url,
            trusted: { !trust.allows($0) }
        )
    }

    private func offer(_ token: String, at page: PageView) async {
        guard let asked = open, asked.field.token == token else { return }
        let offers = await apps.offers(on: asked.place.origin)
        guard open?.field.token == token, page.isInFront, let window = page.window,
              let spot = asked.field.placed(
                  clicked: page.lastClick, scale: page.pageZoom * page.magnification,
                  inMainFrame: asked.frame.isMainFrame
              )
        else {
            if open?.field.token == token { close() }
            return
        }
        let rows = rows(for: offers, on: asked.place)
        guard !rows.isEmpty else {
            close()
            return
        }
        panel = OfferPanel(rows) { [weak self] in self?.close() }
        panel?.show(under: page.onScreen(spot), over: window)
    }

    private func rows(for offers: [PasswordOffer], on place: SignInPlace) -> [OfferPanel.Row] {
        if !offers.isEmpty {
            return offers.map { offer in
                OfferPanel.Row(
                    title: offer.username,
                    detail: "\(offer.app.localizedName) · \(offer.name ?? place.host)",
                    hint: offer.app.bundleIdentifier
                ) { [weak self] in self?.pick(offer) }
            }
        }
        guard apps.unasked > 0, !hinted else { return [] }
        hinted = true
        return [OfferPanel.Row(
            title: "Fill in passwords from an app…", detail: "Choose which app may", hint: nil
        ) { [weak self] in
            self?.close()
            PasswordAppsWindow.show()
        }]
    }

    private func pick(_ offer: PasswordOffer) {
        guard let asked = open, !asked.picked else { return }
        open?.picked = true
        panel?.dismiss()
        panel = nil
        Task {
            var password: String?
            var username = offer.username
            if asked.field.wantsPassword {
                guard let login = await apps.login(offer, on: asked.place.origin) else {
                    return end(asked)
                }
                username = login.username
                password = login.password
            }
            await fill(asked, username: username, password: password)
            end(asked)
        }
    }

    /// An answer that comes late ends its own offer and not the one that is open since.
    private func end(_ asked: Open) {
        if open?.field.token == asked.field.token { close() }
    }

    private func fill(_ asked: Open, username: String, password: String?) async {
        guard open?.field.token == asked.field.token, let host = asked.host,
              let page = host.webView as? PageView, page.isShown else { return }
        page.window?.makeFirstResponder(page)
        _ = try? await page.callAsyncJavaScript(
            SignInScript.fill,
            arguments: [
                "token": asked.field.token, "origin": asked.place.origin,
                "username": username, "password": password as Any? ?? NSNull(),
            ],
            in: asked.frame,
            contentWorld: PageScripts.world
        )
    }
}
