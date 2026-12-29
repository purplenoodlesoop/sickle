import Foundation

extension SidebarHostImpl {
    func pinTab(id: String) {
        Haptics.pin()
        store.dispatch(.tab(.pin(TabID(rawValue: id))))
    }

    func unpinTab(id: String) {
        Haptics.pin()
        store.dispatch(.tab(.unpin(TabID(rawValue: id))))
    }

    func favoriteTab(id: String) {
        Haptics.pin()
        store.dispatch(.tab(.favorite(TabID(rawValue: id))))
    }

    func unfavoriteTab(id: String) {
        Haptics.pin()
        store.dispatch(.tab(.unfavorite(TabID(rawValue: id), into: space)))
    }

    func duplicateTab(id: String) { context.duplicate(TabID(rawValue: id), in: space) }

    func haptic(kind: String) { Haptics.named(kind) }
    func renameTab(id: String, name: String?) { store.dispatch(.tab(.rename(
        TabID(rawValue: id),
        name
    ))) }
    func setEmoji(id: String, emoji: String?) { store.dispatch(.tab(.setEmoji(
        TabID(rawValue: id),
        emoji
    ))) }
}
