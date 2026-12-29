import Foundation

extension AppContext {
    func duplicate(_ id: TabID, in fallback: SpaceID) {
        guard let source = store.state.tab(id) else { return }
        let home = store.state.space(containing: id)
        let target = home?.id ?? fallback
        let live = registry.host(id)
        let copy = Tab(url: live?.webView.url ?? source.url, at: Date())
        if let live { registry.remember(live, as: copy.id, url: copy.url) }
        store.dispatch(.tab(.open(copy, in: target, select: true)))
        guard let space = store.state.space(target), space.tier(of: id) == .today,
              let placement = space.today.placement(of: id.rawValue) else { return }
        store.dispatch(.tab(.moveToToday(copy.id, in: target, index: placement.index + 1)))
    }
}
