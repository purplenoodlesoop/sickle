import WebKit

final class ExtensionSync {
    struct Placement: Equatable {
        var pinned: Bool
        var window: ObjectIdentifier?
        var index: UInt
    }

    unowned let context: AppContext
    private var placements: [TabID: Placement] = [:]

    init(context: AppContext) {
        self.context = context
    }

    func sync() {
        let controller = context.extensions.controller
        var shown: [TabID: (window: BrowserWindowController, index: Int)] = [:]
        for window in context.windows.controllers {
            for (index, host) in window.extensionTabs.enumerated() where shown[host.id] == nil {
                shown[host.id] = (window, index)
            }
        }
        var next: [TabID: Placement] = [:]
        for host in context.registry.live where !host.isPrivate {
            let window = shown[host.id]?.window
            let placement = Placement(
                pinned: context.store.state.tier(of: host.id) != .today,
                window: window.map(ObjectIdentifier.init),
                index: UInt(shown[host.id]?.index ?? 0)
            )
            next[host.id] = placement
            guard let previous = placements[host.id], previous != placement else { continue }
            if previous.pinned != placement.pinned {
                controller.didChangeTabProperties(.pinned, for: host)
            }
            if previous.window != placement.window || previous.index != placement.index {
                let old = context.windows.controllers
                    .first { ObjectIdentifier($0) == previous.window }
                controller.didMoveTab(host, from: Int(previous.index), in: old)
            }
        }
        placements = next
    }
}
