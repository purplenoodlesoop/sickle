import Foundation

nonisolated enum ArchiveInterval: String, Codable, CaseIterable, Sendable {
    case twelveHours
    case day
    case week
    case month
    case never

    var seconds: TimeInterval? {
        switch self {
        case .twelveHours: 12 * 3600
        case .day: 24 * 3600
        case .week: 7 * 24 * 3600
        case .month: 30 * 24 * 3600
        case .never: nil
        }
    }
}

nonisolated enum Tier: String, Codable, Sendable {
    case favorites
    case pinned
    case today
}

nonisolated enum PeekScope: String, Codable, CaseIterable, Sendable {
    case pinned
    case all
    case off
}

nonisolated struct Space: Hashable, Codable, Sendable {
    var id: SpaceID
    var name: String
    var icon: String
    var archiveAfter: ArchiveInterval
    var pinned: [Item]
    var today: [Item]
    var selected: TabID?
    var sidebarWidth: Double?
    var archived: Bool
    var peek: PeekScope
    var theme: SpaceTheme?
    var isPrivate: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, icon, archiveAfter, pinned, today, selected, sidebarWidth, archived, peek,
             theme
        case isPrivate = "private"
    }

    static func incognito() -> Space {
        var space = Space(name: "Incognito", icon: "circle")
        space.isPrivate = true
        space.theme = .incognito
        space.peek = .off
        space.archiveAfter = .never
        return space
    }

    init(id: SpaceID = .fresh(), name: String, icon: String = "circle") {
        self.id = id
        self.name = name
        self.icon = icon
        archiveAfter = .day
        pinned = []
        today = []
        selected = nil
        sidebarWidth = nil
        archived = false
        peek = .pinned
        theme = nil
        isPrivate = false
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(SpaceID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        icon = try container.decodeIfPresent(String.self, forKey: .icon) ?? "circle"
        archiveAfter = try container
            .decodeIfPresent(ArchiveInterval.self, forKey: .archiveAfter) ?? .day
        pinned = try container.decodeIfPresent([Item].self, forKey: .pinned) ?? []
        today = try Self.decodeToday(container)
        selected = try container.decodeIfPresent(TabID.self, forKey: .selected)
        sidebarWidth = try container.decodeIfPresent(Double.self, forKey: .sidebarWidth)
        archived = try container.decodeIfPresent(Bool.self, forKey: .archived) ?? false
        peek = try container.decodeIfPresent(PeekScope.self, forKey: .peek) ?? .pinned
        theme = try container.decodeIfPresent(SpaceTheme.self, forKey: .theme)
        isPrivate = try container.decodeIfPresent(Bool.self, forKey: .isPrivate) ?? false
    }

    private static func decodeToday(_ container: KeyedDecodingContainer<CodingKeys>) throws
        -> [Item]
    {
        try container.decodeIfPresent([TodayEntry].self, forKey: .today)?.map(\.item) ?? []
    }

    var todayTabs: [Tab] { today.allTabs }

    func split(_ id: TabID) -> Split? {
        pinned.split(id) ?? today.split(id)
    }

    func split(containing pane: TabID) -> Split? {
        pinned.split(containing: pane) ?? today.split(containing: pane)
    }

    func updatingSplit(_ id: TabID, _ transform: (Split) -> Split) -> Space {
        var next = self
        next.pinned = pinned.updatingSplit(id, transform)
        next.today = today.updatingSplit(id, transform)
        return next
    }

    func themed(_ theme: SpaceTheme?) -> Space {
        var next = self
        next.theme = theme
        return next
    }

    func peeking(_ scope: PeekScope) -> Space {
        var next = self
        next.peek = scope
        return next
    }

    var tabs: [Tab] { pinned.allTabs + today.allTabs }

    func revealing(_ id: TabID) -> Space {
        withPinned(pinned.revealing(id))
    }

    func tab(_ id: TabID) -> Tab? {
        pinned.tab(id) ?? today.tab(id)
    }

    func tier(of id: TabID) -> Tier? {
        if pinned.contains(tab: id) || pinned.split(id) != nil { return .pinned }
        if today.contains(tab: id) || today.split(id) != nil { return .today }
        return nil
    }

    func updatingTab(_ id: TabID, _ transform: (Tab) -> Tab) -> Space {
        var next = self
        next.pinned = pinned.updatingTab(id, transform)
        next.today = today.updatingTab(id, transform)
        return next
    }

    func removingTab(_ id: TabID) -> Space {
        var next = self
        next.pinned = pinned.removingTab(id)
        next.today = today.removingTab(id)
        if next.selected == id { next.selected = nil }
        return next
    }

    func withPinned(_ pinned: [Item]) -> Space {
        var next = self
        next.pinned = pinned
        return next
    }

    func withToday(_ today: [Item]) -> Space {
        var next = self
        next.today = today
        return next
    }

    func selecting(_ id: TabID?) -> Space {
        var next = self
        next.selected = id
        return next
    }

    func renamed(_ name: String) -> Space {
        var next = self
        next.name = name
        return next
    }

    func withIcon(_ icon: String) -> Space {
        var next = self
        next.icon = icon
        return next
    }

    func archiving(after interval: ArchiveInterval) -> Space {
        var next = self
        next.archiveAfter = interval
        return next
    }

    func withSidebarWidth(_ width: Double?) -> Space {
        var next = self
        next.sidebarWidth = width
        return next
    }

    func withArchived(_ archived: Bool) -> Space {
        var next = self
        next.archived = archived
        return next
    }
}

nonisolated struct TodayEntry: Decodable {
    let item: Item

    init(from decoder: Decoder) throws {
        if let item = try? Item(from: decoder) {
            self.item = item
        } else {
            item = try .tab(Tab(from: decoder))
        }
    }
}
