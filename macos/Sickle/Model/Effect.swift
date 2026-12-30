import Foundation

nonisolated enum Effect: Hashable, Sendable {
    case unload(TabID)
    case load(TabID)
    case navigate(TabID, to: URL)
    case recreate(TabID)
    case reblock(TabID?)
}

nonisolated extension State {
    var tabIDs: Set<TabID> {
        Set(favorites.map(\.id) + spaces.flatMap { $0.tabs.map(\.id) })
    }

    var shownTabs: Set<TabID> {
        Set(spaces.filter { session.openSpaces.contains($0.id) }.flatMap { space -> [TabID] in
            guard let selected = space.selected else { return [] }
            return space.split(selected)?.panes.map(\.id) ?? [selected]
        })
    }

    func tabs(on host: String) -> [TabID] {
        (favorites + spaces.flatMap(\.tabs)).filter { $0.url.host() == host }.map(\.id)
    }
}

nonisolated extension Set<TabID> {
    var ordered: [TabID] { sorted { $0.rawValue < $1.rawValue } }
}

nonisolated extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
