import AppKit

extension AppContext {
    func wireNotifications() {
        notifications.permissions = { [weak self] in
            let answers = self?.store.state.settings.sites.capture ?? []
            return Dictionary(
                answers.filter { $0.kind == .notifications }.map { ($0.host, $0.granted) },
                uniquingKeysWith: { _, last in last }
            )
        }
        notifications.activate = { [weak self] url in self?.bringForward(url) }
        notifications.openWindow = { [weak self] url in
            guard let self, let id = open(url, in: windows.standard?.spaceID) else { return nil }
            return registry.ensure(id)?.webView
        }
        notifications.attach(to: DataStores.shared, pool: registry.pool)
        _ = store.observe { [weak self] previous, state in
            let changes = state.settings.sites
                .notificationChanges(since: previous.settings.sites)
            for (host, granted) in changes {
                self?.notifications.policyChanged(host: host, granted: granted)
            }
        }
    }

    private func bringForward(_ url: URL) {
        NSApp.activate()
        let host = url.host()
        if let shown = registry.hosts.values.first(where: { $0.webView.url?.host() == host }) {
            registry.activate(shown.id)
        } else {
            open(url, in: windows.standard?.spaceID)
        }
    }
}
