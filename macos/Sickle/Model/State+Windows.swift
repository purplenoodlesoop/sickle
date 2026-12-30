import Foundation

/// Which Spaces have a window.
nonisolated extension State {
    /// The Spaces to open windows for when there are none. One that is archived, private or no
    /// longer there has none, and one without a tab only if no other Space is open.
    var restoredSpaces: [SpaceID] {
        let live = liveSpaces
        let open = session.openSpaces.uniqued()
            .compactMap { id in live.first { $0.id == id } }
        let filled = open.filter(hasContent)
        if !filled.isEmpty { return filled.map(\.id) }
        let active = live.first { $0.id == session.activeSpace }
        return (active ?? open.first ?? live.first).map { [$0.id] } ?? []
    }

    /// The Space for a window whose own was archived or removed, none if every other Space has
    /// a window already.
    func successor(besides shown: Set<SpaceID>) -> SpaceID? {
        let free = liveSpaces.map(\.id).filter { !shown.contains($0) }
        return ([session.activeSpace].compactMap(\.self) + session.openSpaces + free)
            .first(where: free.contains)
    }

    /// Whether a window can show this Space. A private one lives as long as its window does.
    func isShowable(_ id: SpaceID) -> Bool {
        space(id).map { !$0.archived } ?? false
    }

    private func hasContent(_ space: Space) -> Bool {
        !space.tabs.isEmpty || favorites.contains { $0.id == space.selected }
    }
}
