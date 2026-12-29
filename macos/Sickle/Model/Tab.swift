import Foundation

nonisolated struct Tab: Hashable, Codable, Sendable {
    var id: TabID
    var url: URL
    var title: String
    var customTitle: String?
    var emoji: String?
    var home: URL?
    var scrollY: Double
    var createdAt: Date
    var activatedAt: Date
    var iconUrl: URL?

    init(id: TabID = .fresh(), url: URL, title: String = "", at now: Date) {
        self.id = id
        self.url = url
        self.title = title
        customTitle = nil
        emoji = nil
        home = nil
        scrollY = 0
        createdAt = now
        activatedAt = now
        iconUrl = nil
    }

    func withIcon(_ url: URL?) -> Tab {
        var next = self
        next.iconUrl = url
        return next
    }

    var displayTitle: String {
        if let customTitle, !customTitle.isEmpty { return customTitle }
        if isLocalhost { return localhostTitle }
        return title.isEmpty ? url.host() ?? url.absoluteString : title
    }

    var isLocalhost: Bool {
        guard let host = url.host() else { return false }
        return host == "localhost" || host == "127.0.0.1" || host == "::1"
            || host.hasSuffix(".localhost")
    }

    var awayFromHome: Bool {
        guard let home else { return false }
        return home != url
    }

    func navigated(to url: URL, title: String) -> Tab {
        var next = self
        next.title = title.isEmpty && url == self.url ? self.title : title
        next.url = url
        return next
    }

    func titled(_ title: String) -> Tab {
        guard !title.isEmpty else { return self }
        var next = self
        next.title = title
        return next
    }

    func renamed(_ name: String?) -> Tab {
        var next = self
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        next.customTitle = trimmed.isEmpty ? nil : trimmed
        return next
    }

    func withEmoji(_ emoji: String?) -> Tab {
        var next = self
        next.emoji = emoji.flatMap { $0.isEmpty ? nil : $0 }
        return next
    }

    func pinned() -> Tab {
        var next = self
        next.home = url
        return next
    }

    func unpinned() -> Tab {
        var next = self
        next.home = nil
        return next
    }

    func homeSetHere() -> Tab {
        var next = self
        next.home = url
        return next
    }

    func activated(at now: Date) -> Tab {
        var next = self
        next.activatedAt = now
        return next
    }

    func scrolled(to y: Double) -> Tab {
        var next = self
        next.scrollY = y
        return next
    }

    private var localhostTitle: String {
        let port = url.port.map { ":\($0)" } ?? ""
        return title
            .isEmpty ? "localhost\(port)" : "\(title) · \(port.isEmpty ? "localhost" : port)"
    }
}
