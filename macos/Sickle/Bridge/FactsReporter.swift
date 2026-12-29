import AppKit
import Foundation

/// What only the Mac app knows and the core's sidebar views need: each loaded page's
/// state, where each tab's icon is cached, what is playing, why blocking failed and
/// whether macOS is in dark mode. Sent to the core whenever it changes.
nonisolated struct NativeFacts: Codable, Equatable, Sendable {
    struct Page: Codable, Equatable, Sendable {
        var loading: Bool
        var audible: Bool
        var mediaTitle: String?
        var muted: Bool
        var hasVideo: Bool
        var canGoBack: Bool
        var canGoForward: Bool
        var translated: Bool
    }

    var pages: [String: Page]
    var icons: [String: String]
    var playing: [String]
    var blockingProblem: String?
    var systemDark: Bool
}

@MainActor
final class FactsReporter {
    init(registry: TabRegistry, icons: IconCache, store: AppStore) {
        self.registry = registry
        self.icons = icons
        self.store = store
        appearance = NSApp.observe(\.effectiveAppearance) { _, _ in
            Task { @MainActor [weak self] in self?.changed() }
        }
    }

    private let registry: TabRegistry
    private let icons: IconCache
    private let store: AppStore
    private var appearance: NSKeyValueObservation?
    private var sent: NativeFacts?
    private var scheduled = false

    func changed() {
        guard !scheduled else { return }
        scheduled = true
        Task { [weak self] in self?.report() }
    }

    private func report() {
        scheduled = false
        let facts = current
        guard facts != sent,
              let data = try? JSONEncoder().encode(facts),
              let json = String(data: data, encoding: .utf8) else { return }
        sent = facts
        store.report(facts: json)
    }

    private var current: NativeFacts {
        let state = store.state
        let tabs = state.spaces.flatMap(\.tabs) + state.favorites + state.archive.map(\.tab)
        let wanted = tabs.compactMap(\.iconUrl)
        self.icons.warm(wanted)
        let icons = wanted.reduce(into: [String: String]()) { found, url in
            found[url.absoluteString] = self.icons.path(url)
        }
        return NativeFacts(
            pages: Dictionary(uniqueKeysWithValues: registry.liveIDs.compactMap { id in
                registry.host(id).map { (id.rawValue, Self.page(of: $0)) }
            }),
            icons: icons,
            playing: registry.playing.map(\.id.rawValue).sorted(),
            blockingProblem: registry.filters.problems.first,
            systemDark: NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        )
    }

    private static func page(of host: TabHost) -> NativeFacts.Page {
        NativeFacts.Page(
            loading: host.loading,
            audible: host.audible,
            mediaTitle: host.media.title.isEmpty ? nil : host.media.title,
            muted: host.media.muted,
            hasVideo: host.media.hasVideo,
            canGoBack: host.webView.canGoBack,
            canGoForward: host.webView.canGoForward,
            translated: host.translating
        )
    }
}
