import Foundation

nonisolated enum SplitAction: Sendable {
    case create(TabID, with: TabID)
    case add(TabID, to: TabID)
    case pop(TabID)
    case focus(TabID, at: Date)
    case setLayout(TabID, SplitLayout)
    case setFractions(TabID, [Double])
    case fromFolder(FolderID)
    case toFolder(TabID)
}

nonisolated extension State {
    func split(_ id: TabID) -> Split? {
        spaces.lazy.compactMap { $0.split(id) }.first
    }

    func split(containing pane: TabID) -> Split? {
        spaces.lazy.compactMap { $0.split(containing: pane) }.first
    }

    func folder(_ id: FolderID) -> (Space, Folder)? {
        for space in spaces {
            if let folder = space.pinned.folder(id) { return (space, folder) }
        }
        return nil
    }
}
