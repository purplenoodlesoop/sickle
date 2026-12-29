import Foundation

nonisolated struct Folder: Hashable, Codable, Sendable {
    var id: FolderID
    var name: String
    var collapsed: Bool
    var items: [Item]

    init(id: FolderID = .fresh(), name: String, items: [Item] = []) {
        self.id = id
        self.name = name
        collapsed = false
        self.items = items
    }

    func renamed(_ name: String) -> Folder {
        var next = self
        next.name = name
        return next
    }

    func toggled() -> Folder {
        var next = self
        next.collapsed.toggle()
        return next
    }

    func expanded() -> Folder {
        var next = self
        next.collapsed = false
        return next
    }

    func withItems(_ items: [Item]) -> Folder {
        var next = self
        next.items = items
        return next
    }

    var tabs: [Tab] { items.flatMap(\.tabs) }
}

nonisolated enum SplitLayout: String, Codable, Sendable {
    case row
    case grid
}

nonisolated struct Split: Hashable, Codable, Sendable {
    static let capacity = 4

    var id: TabID
    var panes: [Tab]
    var layout: SplitLayout
    var focused: TabID?
    var fractions: [Double]

    init(id: TabID = .fresh(), panes: [Tab], layout: SplitLayout = .row) {
        self.id = id
        self.panes = panes
        self.layout = layout
        focused = panes.first?.id
        fractions = []
    }

    var hasRoom: Bool { panes.count < Self.capacity }

    func pane(_ id: TabID) -> Tab? { panes.first { $0.id == id } }

    func adding(_ tab: Tab) -> Split {
        guard hasRoom, pane(tab.id) == nil else { return self }
        var next = self
        next.panes.append(tab)
        next.fractions = []
        return next
    }

    func removing(_ id: TabID) -> Split {
        var next = self
        next.panes.removeAll { $0.id == id }
        next.fractions = []
        if next.focused == id { next.focused = next.panes.first?.id }
        return next
    }

    func focusing(_ id: TabID) -> Split {
        guard pane(id) != nil else { return self }
        var next = self
        next.focused = id
        return next
    }

    func laidOut(_ layout: SplitLayout) -> Split {
        var next = self
        next.layout = layout
        next.fractions = []
        return next
    }

    func withFractions(_ fractions: [Double]) -> Split {
        var next = self
        next.fractions = fractions
        return next
    }

    func mappingPanes(_ transform: (Tab) -> Tab) -> Split {
        var next = self
        next.panes = panes.map(transform)
        return next
    }

    var focusedPane: Tab? { focused.flatMap(pane) ?? panes.first }
}

nonisolated enum Item: Hashable, Codable, Sendable {
    case tab(Tab)
    case folder(Folder)
    case split(Split)

    var tabs: [Tab] {
        switch self {
        case let .tab(tab): [tab]
        case let .folder(folder): folder.tabs
        case let .split(split): split.panes
        }
    }

    var tab: Tab? {
        if case let .tab(tab) = self { return tab }
        return nil
    }

    var folder: Folder? {
        if case let .folder(folder) = self { return folder }
        return nil
    }

    var split: Split? {
        if case let .split(split) = self { return split }
        return nil
    }

    var id: String {
        switch self {
        case let .tab(tab): tab.id.rawValue
        case let .folder(folder): folder.id.rawValue
        case let .split(split): split.id.rawValue
        }
    }
}

nonisolated enum Slot: Hashable, Codable, Sendable {
    case root
    case folder(FolderID)
}

nonisolated struct Placement: Hashable, Sendable {
    var slot: Slot
    var index: Int
}
