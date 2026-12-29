import Foundation

nonisolated struct State: Hashable, Sendable {
    var spaces: [Space]
    var favorites: [Tab]
    var archive: [ArchivedTab]
    var settings: Settings
    var session: Session
    var shortcuts: [String: KeyCombo]
    var rules: [Rule]
    var history: [HistoryEntry]

    static let empty = State(
        spaces: [],
        favorites: [],
        archive: [],
        settings: .standard,
        session: .empty,
        shortcuts: [:],
        rules: [],
        history: []
    )

    static func initial() -> State {
        var state = State.empty
        let space = Space(name: "Personal", icon: "sparkles")
        state.spaces = [space]
        state.session = Session(openSpaces: [space.id], activeSpace: space.id)
        return state
    }

    func selectionOrder(in space: Space) -> [TabID] {
        favorites.map(\.id) + space.pinned.selectableIds + space.today.selectableIds
    }

    func space(_ id: SpaceID) -> Space? {
        spaces.first { $0.id == id }
    }

    func space(containing tab: TabID) -> Space? {
        spaces.first { $0.tab(tab) != nil || $0.split(tab) != nil }
    }

    func tab(_ id: TabID) -> Tab? {
        favorites.first { $0.id == id } ?? space(containing: id)?.tab(id)
    }

    func tier(of id: TabID) -> Tier? {
        if favorites.contains(where: { $0.id == id }) { return .favorites }
        return spaces.lazy.compactMap { $0.tier(of: id) }.first
    }

    var liveSpaces: [Space] { spaces.filter { !$0.archived && !$0.isPrivate } }

    var persisted: State {
        var next = self
        next.spaces = spaces.filter { !$0.isPrivate }
        let kept = Set(next.spaces.map(\.id))
        next.session = Session(
            openSpaces: session.openSpaces.filter(kept.contains),
            activeSpace: session.activeSpace.flatMap { kept.contains($0) ? $0 : nil }
        )
        return next
    }

    func updatingSpace(_ id: SpaceID, _ transform: (Space) -> Space) -> State {
        var next = self
        next.spaces = spaces.map { $0.id == id ? transform($0) : $0 }
        return next
    }

    func updatingTab(_ id: TabID, _ transform: (Tab) -> Tab) -> State {
        var next = self
        next.favorites = favorites.map { $0.id == id ? transform($0) : $0 }
        next.spaces = spaces.map { $0.updatingTab(id, transform) }
        return next
    }

    func removingTab(_ id: TabID) -> State {
        var next = self
        next.favorites.removeAll { $0.id == id }
        next.spaces = spaces.map { $0.removingTab(id) }
        return next
    }

    func withFavorites(_ favorites: [Tab]) -> State {
        var next = self
        next.favorites = favorites
        return next
    }

    func withArchive(_ archive: [ArchivedTab]) -> State {
        var next = self
        next.archive = archive
        return next
    }

    func withHistory(_ history: [HistoryEntry]) -> State {
        var next = self
        next.history = history
        return next
    }

    func withSession(_ session: Session) -> State {
        var next = self
        next.session = session
        return next
    }

    func withSettings(_ settings: Settings) -> State {
        var next = self
        next.settings = settings
        return next
    }

    func withShortcuts(_ shortcuts: [String: KeyCombo]) -> State {
        var next = self
        next.shortcuts = shortcuts
        return next
    }

    func withRules(_ rules: [Rule]) -> State {
        var next = self
        next.rules = rules
        return next
    }
}
