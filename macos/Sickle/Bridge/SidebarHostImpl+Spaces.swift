import Foundation

extension SidebarHostImpl {
    func switchSpace(id: String) { context.windows.show(SpaceID(rawValue: id), in: window) }

    func createSpace(name: String) {
        let created = Space(name: name)
        Task {
            await store.send(.space(.create(created)))
            context.windows.show(created.id, in: window)
        }
    }

    func renameSpace(id: String, name: String) { store.dispatch(.space(.rename(
        SpaceID(rawValue: id),
        name
    ))) }
    func setSpaceIcon(id: String, icon: String) { store.dispatch(.space(.setIcon(
        SpaceID(rawValue: id),
        icon
    ))) }
    func reorderSpaces(ids: [String]) {
        store.dispatch(.space(.reorder(ids.map(SpaceID.init(rawValue:)))))
    }

    func archiveSpace(id: String) { store.dispatch(.space(.archive(SpaceID(rawValue: id)))) }
    func restoreSpace(id: String) { store.dispatch(.space(.restore(SpaceID(rawValue: id)))) }
}
