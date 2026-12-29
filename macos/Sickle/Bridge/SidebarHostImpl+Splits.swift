import Foundation

extension SidebarHostImpl {
    func splitTabs(id: String, withId: String) {
        store.dispatch(.split(.create(TabID(rawValue: id), with: TabID(rawValue: withId))))
    }

    func addToSplit(splitId: String, tabId: String) {
        store.dispatch(.split(.add(TabID(rawValue: tabId), to: TabID(rawValue: splitId))))
    }

    func popPane(tabId: String) { store.dispatch(.split(.pop(TabID(rawValue: tabId)))) }
    func focusPane(tabId: String) {
        store.dispatch(.split(.focus(TabID(rawValue: tabId), at: Date())))
    }

    func setSplitLayout(splitId: String, layout: String) {
        SplitLayout(rawValue: layout).map { store.dispatch(.split(.setLayout(
            TabID(rawValue: splitId),
            $0
        ))) }
    }

    func folderToSplit(folderId: String) {
        store.dispatch(.split(.fromFolder(FolderID(rawValue: folderId))))
    }

    func splitToFolder(splitId: String) {
        store.dispatch(.split(.toFolder(TabID(rawValue: splitId))))
    }
}
