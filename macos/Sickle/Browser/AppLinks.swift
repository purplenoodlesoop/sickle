import AppKit

enum AppLinks {
    static let direct: Set<String> = [
        "mailto",
        "tel",
        "facetime",
        "facetime-audio",
        "sms",
        "imessage",
    ]
    private static var pending: Set<String> = []

    enum Answer {
        case open
        case always
        case cancel
    }

    static func open(_ url: URL, from page: URL?, in window: NSWindow?, store: AppStore) {
        guard let scheme = url.scheme?.lowercased() else { return }
        let host = page?.host() ?? ""
        let sites = store.state.settings.sites
        if direct.contains(scheme) || sites.allowsAppLink(host: host, scheme: scheme) {
            NSWorkspace.shared.open(url)
            return
        }
        let key = SiteAnswers.appLinkKey(host: host, scheme: scheme)
        guard !pending.contains(key) else { return }
        pending.insert(key)
        Task {
            defer { pending.remove(key) }
            switch await ask(scheme: scheme, for: url, host: host, on: window) {
            case .open:
                NSWorkspace.shared.open(url)
            case .always:
                store.dispatch(.settings(.appLink(host: host, scheme: scheme)))
                NSWorkspace.shared.open(url)
            case .cancel:
                break
            }
        }
    }

    private static func ask(
        scheme: String,
        for url: URL,
        host: String,
        on window: NSWindow?
    ) async -> Answer {
        let alert = NSAlert()
        guard let app = NSWorkspace.shared.urlForApplication(toOpen: url) else {
            alert.messageText = "No app on this Mac opens “\(scheme)” links"
            alert.addButton(withTitle: "OK")
            _ = await present(alert, on: window)
            return .cancel
        }
        let name = (FileManager.default.displayName(atPath: app.path) as NSString)
            .deletingPathExtension
        alert.messageText = "Open “\(scheme)” link in \(name)?"
        alert
            .informativeText =
            "\(host.isEmpty ? "This page" : host) wants to open a link in \(name)."
        alert.addButton(withTitle: "Open")
        if !host.isEmpty { alert.addButton(withTitle: "Always Open for \(host)") }
        alert.addButton(withTitle: "Cancel")
        switch await present(alert, on: window) {
        case .alertFirstButtonReturn: return .open
        case .alertSecondButtonReturn: return host.isEmpty ? .cancel : .always
        default: return .cancel
        }
    }

    private static func present(
        _ alert: NSAlert,
        on window: NSWindow?
    ) async -> NSApplication.ModalResponse {
        if let window { return await alert.beginSheetModal(for: window) }
        return alert.runModal()
    }
}
