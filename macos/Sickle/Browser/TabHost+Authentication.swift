import AppKit
import WebKit

extension TabHost {
    private static let passwordMethods: Set<String> = [
        NSURLAuthenticationMethodHTTPBasic, NSURLAuthenticationMethodHTTPDigest,
        NSURLAuthenticationMethodNTLM,
    ]

    func webView(
        _ webView: WKWebView,
        respondTo challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        let space = challenge.protectionSpace
        if space.authenticationMethod == NSURLAuthenticationMethodServerTrust {
            return serverTrustDisposition(for: space)
        }
        guard Self.passwordMethods.contains(space.authenticationMethod),
              challenge.previousFailureCount < 3, let window = webView.window
        else { return (.performDefaultHandling, nil) }
        guard let credential = await askPassword(for: space, on: window) else {
            return (.performDefaultHandling, nil)
        }
        return (.useCredential, credential)
    }

    private func askPassword(
        for space: URLProtectionSpace,
        on window: NSWindow
    ) async -> URLCredential? {
        let alert = NSAlert()
        alert.messageText = "Sign in to \(space.host)"
        alert.informativeText = space.realm.map { "The site says: “\($0)”" }
            ?? "The site asks for a user name and password."
        alert.addButton(withTitle: "Sign In")
        alert.addButton(withTitle: "Cancel")
        let form = NSStackView(frame: NSRect(x: 0, y: 0, width: 300, height: 56))
        form.orientation = .vertical
        form.spacing = 6
        let user = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        user.placeholderString = "User name"
        let password = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        password.placeholderString = "Password"
        form.addArrangedSubview(user)
        form.addArrangedSubview(password)
        for field in [user, password] {
            field.widthAnchor.constraint(equalToConstant: 300).isActive = true
        }
        alert.accessoryView = form
        alert.window.initialFirstResponder = user
        guard await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
        else { return nil }
        return URLCredential(
            user: user.stringValue, password: password.stringValue, persistence: .forSession
        )
    }
}
