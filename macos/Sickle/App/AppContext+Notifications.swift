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
        _ = store.observe { [weak self] state, previous in
            let answers = state.settings.sites.capture.filter { $0.kind == .notifications }
            let before = Set(previous.settings.sites.capture.filter { $0.kind == .notifications })
            for answer in answers where !before.contains(answer) {
                self?.notifications.policyChanged(host: answer.host, granted: answer.granted)
            }
            let hosts = Set(answers.map(\.host))
            for answer in before where !hosts.contains(answer.host) {
                self?.notifications.policyChanged(host: answer.host, granted: false)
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
