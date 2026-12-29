import AppKit
import WebKit

extension TabHost {
    private func origin(of frame: WKFrameInfo) -> String {
        let host = frame.securityOrigin.host
        return host.isEmpty ? "This page" : host
    }

    private func panel(_ title: String, _ detail: String, buttons: [String]) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        for button in buttons {
            alert.addButton(withTitle: button)
        }
        return alert
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo
    ) async {
        guard let window = webView.window else { return }
        let alert = panel("\(origin(of: frame)) says", message, buttons: ["OK"])
        _ = await alert.beginSheetModal(for: window)
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo
    ) async -> Bool {
        guard let window = webView.window else { return false }
        let alert = panel("\(origin(of: frame)) asks", message, buttons: ["OK", "Cancel"])
        return await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptTextInputPanelWithPrompt prompt: String,
        defaultText: String?,
        initiatedByFrame frame: WKFrameInfo
    ) async -> String? {
        guard let window = webView.window else { return nil }
        let alert = panel("\(origin(of: frame)) asks", prompt, buttons: ["OK", "Cancel"])
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        field.stringValue = defaultText ?? ""
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        guard await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
        else { return nil }
        return field.stringValue
    }

    func webView(
        _ webView: WKWebView,
        runOpenPanelWith parameters: WKOpenPanelParameters,
        initiatedByFrame _: WKFrameInfo
    ) async -> [URL]? {
        guard let window = webView.window else { return nil }
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = parameters.allowsDirectories
        panel.canChooseFiles = true
        guard await panel.beginSheetModal(for: window) == .OK else { return nil }
        return panel.urls
    }

    func webView(
        _: WKWebView,
        requestMediaCapturePermissionFor origin: WKSecurityOrigin,
        initiatedByFrame _: WKFrameInfo,
        type: WKMediaCaptureType
    ) async -> WKPermissionDecision {
        let kind: CaptureKind = switch type {
        case .camera: .camera
        case .microphone: .microphone
        case .cameraAndMicrophone: .cameraAndMicrophone
        @unknown default: .cameraAndMicrophone
        }
        return await permission(host: origin.host, kind: kind) ? .grant : .deny
    }

    func webView(
        _: WKWebView,
        requestDeviceOrientationAndMotionPermissionFor _: WKSecurityOrigin,
        initiatedByFrame _: WKFrameInfo
    ) async -> WKPermissionDecision {
        .grant
    }

    @objc(_webView:requestGeolocationPermissionForOrigin:initiatedByFrame:decisionHandler:)
    func webView(
        _: WKWebView,
        requestGeolocationPermissionFor origin: WKSecurityOrigin,
        initiatedBy _: WKFrameInfo,
        decisionHandler: @escaping (Bool) -> Void
    ) {
        Task { await decisionHandler(permission(host: origin.host, kind: .location)) }
    }

    @objc(_webView:requestNotificationPermissionForSecurityOrigin:decisionHandler:)
    func webView(
        _: WKWebView,
        requestNotificationPermissionFor origin: WKSecurityOrigin,
        decisionHandler: @escaping (Bool) -> Void
    ) {
        Task { await decisionHandler(permission(host: origin.host, kind: .notifications)) }
    }

    @objc(_webView:requestStorageAccessPanelForDomain:underCurrentDomain:completionHandler:)
    func webView(
        _ webView: WKWebView,
        requestStorageAccessPanelFor domain: String,
        underCurrentDomain current: String,
        completionHandler: @escaping (Bool) -> Void
    ) {
        guard let window = webView.window else {
            completionHandler(false)
            return
        }
        let alert = panel(
            "Allow \(domain) to use its cookies and website data on \(current)?",
            "It will know you visited \(current).",
            buttons: ["Allow", "Don’t Allow"]
        )
        Task {
            await completionHandler(alert.beginSheetModal(for: window) == .alertFirstButtonReturn)
        }
    }

    @objc(_webView:runBeforeUnloadConfirmPanelWithMessage:initiatedByFrame:completionHandler:)
    func webView(
        _ webView: WKWebView,
        runBeforeUnloadConfirmPanelWithMessage _: String,
        initiatedBy _: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        guard let window = webView.window else {
            completionHandler(true)
            return
        }
        let alert = panel(
            "Leave this page?", "Changes you made may not be saved.", buttons: ["Leave", "Stay"]
        )
        Task {
            await completionHandler(alert.beginSheetModal(for: window) == .alertFirstButtonReturn)
        }
    }

    private func permission(host: String, kind: CaptureKind) async -> Bool {
        if let known = store.state.settings.sites.captureAnswer(host: host, kind: kind) {
            return known
        }
        guard let window = webView.window, !host.isEmpty else { return false }
        let alert = panel(
            "Allow \(host) to \(kind.wording)?",
            "Sickle keeps this answer for \(host).",
            buttons: ["Allow", "Don’t Allow"]
        )
        let granted = await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
        store.dispatch(.settings(.capture(host: host, kind: kind, granted: granted)))
        return granted
    }
}
