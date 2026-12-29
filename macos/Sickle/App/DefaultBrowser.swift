import AppKit
import UniformTypeIdentifiers

/// Asks macOS to make Sickle the default browser. The system confirms the change with
/// its own dialog, as it does for every browser.
@MainActor
enum DefaultBrowser {
    static func claim() {
        let app = Bundle.main.bundleURL
        Task {
            do {
                try await NSWorkspace.shared.setDefaultApplication(
                    at: app, toOpenURLsWithScheme: "https"
                )
                try await NSWorkspace.shared.setDefaultApplication(
                    at: app, toOpenURLsWithScheme: "http"
                )
                try await NSWorkspace.shared.setDefaultApplication(at: app, toOpen: .html)
            } catch {
                NSLog("default browser: %@", error.localizedDescription)
            }
        }
    }
}
