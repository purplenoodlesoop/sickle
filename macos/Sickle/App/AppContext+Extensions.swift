import AppKit

extension AppContext {
    func wireExtensions() {
        _ = extensionHost
        extensions.changed = { [weak self] in self?.refreshWindows() }
        extensions.bindings = { [weak self] in self?.store.state.shortcuts ?? [:] }
        extensions.confirm = { [weak self] offer in
            await PermissionSheet.ask(offer, verb: offer.verb, on: self?.windows.current?.window)
        }
        registry.extensionWindow = { [weak self] id in
            guard let self else { return nil }
            let favorite = store.state.favorites.contains { $0.id == id }
            return windows.controllers.first { window in
                guard let space = window.space else { return false }
                return (favorite && !space.isPrivate) || space.tabs.contains { $0.id == id }
            }
        }
        registry.activate = { [weak self] id in
            guard let self, let window = windows.standard else { return }
            windows.focus(id, from: window)
        }
        registry.storeRequest = { [weak self] host, body, reply in
            self?.storeRequested(body, from: host, reply: reply)
        }
        extensions.start()
        _ = store.observe { [weak self] _, _ in self?.extensionSync.sync() }
    }

    private func storeRequested(
        _ body: [String: Any],
        from _: TabHost,
        reply: @escaping ([String: Any]) -> Void
    ) {
        guard let action = body["action"] as? String, let id = body["id"] as? String,
              StoreLink.isID(id)
        else {
            reply(["error": "Bad request"])
            return
        }
        switch action {
        case "state":
            reply(["installed": extensions.record(storeID: id) != nil])
        case "install":
            Task {
                let failure = await extensions.install(link: id)
                reply(
                    failure
                        .map { ["error": $0] } ??
                        ["installed": extensions.record(storeID: id) != nil]
                )
            }
        case "remove":
            if let record = extensions.record(storeID: id) {
                extensions.remove(record.id)
            }
            reply(["installed": false])
        default:
            reply(["error": "Bad request"])
        }
    }
}
