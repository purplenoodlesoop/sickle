import AppKit
import WebKit

extension AppContext {
    /// Removes cookies, caches and storage of every site from the profile's data store,
    /// after a sheet on the window confirms it. Open pages keep running; they find
    /// themselves signed out on their next request.
    func clearAllWebsiteData(in window: NSWindow?) {
        confirm(
            "Clear all cookies and website data?",
            "Every site forgets you: you are signed out everywhere and caches are emptied. "
                + "History, tabs and site permissions are kept.",
            in: window
        ) {
            let types = WKWebsiteDataStore.allWebsiteDataTypes()
            await DataStores.shared.removeData(ofTypes: types, modifiedSince: .distantPast)
            NSLog("website data: cleared everything")
        }
    }

    /// Removes the data of the selected tab's site, its registrable domain and every
    /// subdomain, from the store the tab uses, and reloads that site's loaded tabs.
    func clearSiteData(of id: TabID, in window: NSWindow?) {
        guard let tabHost = registry.host(id), let host = tabHost.webView.url?.host(),
              !host.isEmpty else { return }
        let store = tabHost.webView.configuration.websiteDataStore
        confirm(
            "Clear cookies and website data for \(host)?",
            "You are signed out of \(host) and its stored data and caches are removed.",
            in: window
        ) { [weak self] in
            let types = WKWebsiteDataStore.allWebsiteDataTypes()
            let records = await store.dataRecords(ofTypes: types).filter {
                WebsiteData.covers($0.displayName, host: host)
            }
            await store.removeData(ofTypes: types, for: records)
            NSLog("website data: cleared %ld records for %@", records.count, host)
            let domains = records.map(\.displayName) + [host]
            self?.registry.hosts.values.filter { page in
                guard let other = page.webView.url?.host() else { return false }
                return domains.contains { WebsiteData.covers($0, host: other) }
            }.forEach { $0.webView.reload() }
        }
    }

    private func confirm(
        _ title: String, _ detail: String, in window: NSWindow?,
        then clear: @escaping @MainActor () async -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        alert.addButton(withTitle: "Clear")
        alert.addButton(withTitle: "Cancel")
        Task { @MainActor in
            let answer = if let window {
                await alert.beginSheetModal(for: window)
            } else {
                alert.runModal()
            }
            guard answer == .alertFirstButtonReturn else { return }
            await clear()
        }
    }
}

nonisolated enum WebsiteData {
    /// A data record is named by its registrable domain; it belongs to a host that is
    /// that domain or one of its subdomains.
    static func covers(_ record: String, host: String) -> Bool {
        let record = record.lowercased()
        let host = host.lowercased()
        return host == record || host.hasSuffix(".\(record)") || record.hasSuffix(".\(host)")
    }
}
