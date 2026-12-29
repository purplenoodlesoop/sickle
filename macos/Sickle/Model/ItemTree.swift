import Foundation

nonisolated extension [Item] {
    var allTabs: [Tab] { flatMap(\.tabs) }

    var selectableIds: [TabID] {
        flatMap { item -> [TabID] in
            switch item {
            case let .tab(tab): [tab.id]
            case let .split(split): [split.id]
            case let .folder(folder): folder.items.selectableIds
            }
        }
    }

    func tab(_ id: TabID) -> Tab? {
        allTabs.first { $0.id == id }
    }

    func revealing(_ id: TabID) -> [Item] {
        map { item in
            guard case let .folder(folder) = item,
                  folder.items.contains(tab: id) || folder.items.split(containing: id) != nil
            else { return item }
            return .folder(folder.expanded().withItems(folder.items.revealing(id)))
        }
    }

    func contains(tab id: TabID) -> Bool {
        tab(id) != nil
    }

    func split(_ id: TabID) -> Split? {
        for item in self {
            switch item {
            case let .split(split) where split.id == id: return split
            case let .folder(folder):
                if let inner = folder.items.split(id) { return inner }
            default: continue
            }
        }
        return nil
    }

    func split(containing pane: TabID) -> Split? {
        for item in self {
            switch item {
            case let .split(split) where split.pane(pane) != nil: return split
            case let .folder(folder):
                if let inner = folder.items.split(containing: pane) { return inner }
            default: continue
            }
        }
        return nil
    }

    func folder(_ id: FolderID) -> Folder? {
        for item in self {
            switch item {
            case let .folder(folder):
                if folder.id == id { return folder }
                if let inner = folder.items.folder(id) { return inner }
            default:
                continue
            }
        }
        return nil
    }

    func contains(folder id: FolderID) -> Bool {
        folder(id) != nil
    }

    func mapTabs(_ transform: (Tab) -> Tab) -> [Item] {
        map { item in
            switch item {
            case let .tab(tab): .tab(transform(tab))
            case let .folder(folder): .folder(folder.withItems(folder.items.mapTabs(transform)))
            case let .split(split): .split(split.mappingPanes(transform))
            }
        }
    }

    func updatingTab(_ id: TabID, _ transform: (Tab) -> Tab) -> [Item] {
        mapTabs { $0.id == id ? transform($0) : $0 }
    }

    func updatingFolder(_ id: FolderID, _ transform: (Folder) -> Folder) -> [Item] {
        map { item in
            switch item {
            case .tab, .split: item
            case let .folder(folder):
                folder.id == id
                    ? .folder(transform(folder))
                    : .folder(folder.withItems(folder.items.updatingFolder(id, transform)))
            }
        }
    }

    func updatingSplit(_ id: TabID, _ transform: (Split) -> Split) -> [Item] {
        map { item in
            switch item {
            case .tab: item
            case let .split(split): split.id == id ? .split(transform(split)) : item
            case let .folder(folder):
                .folder(folder.withItems(folder.items.updatingSplit(id, transform)))
            }
        }
    }

    func removingTab(_ id: TabID) -> [Item] {
        compactMap { item in
            switch item {
            case let .tab(tab): tab.id == id ? nil : item
            case let .folder(folder): .folder(folder.withItems(folder.items.removingTab(id)))
            case let .split(split):
                split.id == id ? nil : Self.collapsed(split.removing(id))
            }
        }
    }

    static func collapsed(_ split: Split) -> Item? {
        switch split.panes.count {
        case 0: nil
        case 1: .tab(split.panes[0])
        default: .split(split)
        }
    }

    func removingFolder(_ id: FolderID) -> [Item] {
        compactMap { item in
            switch item {
            case .tab, .split: item
            case let .folder(folder):
                folder.id == id ? nil : .folder(folder.withItems(folder.items.removingFolder(id)))
            }
        }
    }

    func replacing(_ id: String, with replacement: Item?) -> [Item] {
        compactMap { item in
            if item.id == id { return replacement }
            if case let .folder(folder) = item {
                return .folder(folder.withItems(folder.items.replacing(id, with: replacement)))
            }
            return item
        }
    }

    func inserting(_ item: Item, at placement: Placement) -> [Item] {
        switch placement.slot {
        case .root:
            var next = self
            next.insert(item, at: Swift.min(Swift.max(placement.index, 0), next.count))
            return next
        case let .folder(id):
            return updatingFolder(id) { folder in
                folder.withItems(
                    folder.items.inserting(item, at: Placement(slot: .root, index: placement.index))
                )
            }
        }
    }

    func adjusted(_ placement: Placement, removing id: String) -> Placement {
        guard let before = self.placement(of: id), before.slot == placement.slot,
              before.index < placement.index
        else { return placement }
        return Placement(slot: placement.slot, index: placement.index - 1)
    }

    func placement(of id: String, in slot: Slot = .root) -> Placement? {
        for (index, item) in enumerated() {
            if item.id == id { return Placement(slot: slot, index: index) }
            if case let .folder(folder) = item,
               let inner = folder.items.placement(of: id, in: .folder(folder.id))
            {
                return inner
            }
        }
        return nil
    }
}

nonisolated extension [TabID] {
    func stepped(from current: TabID?, by step: Int) -> TabID? {
        guard !isEmpty else { return nil }
        guard let current, let index = firstIndex(of: current) else {
            return step > 0 ? first : last
        }
        return self[(index + step + count) % count]
    }
}
