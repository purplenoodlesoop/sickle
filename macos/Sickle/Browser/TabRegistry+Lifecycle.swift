import WebKit

extension TabRegistry {
    func reapplyBoosts() {
        for host in hosts.values {
            host.reapplyBoosts()
        }
    }

    func applyBlocking() {
        for host in hosts.values {
            host.refreshBlocking()
        }
    }

    func discard(_ id: TabID) {
        guard let host = hosts.removeValue(forKey: id) else { return }
        store.dispatch(.tab(.scrolled(id, host.scrollY)))
        remember(host)
        if !host.isPrivate {
            extensions.controller.didCloseTab(host, windowIsClosing: false)
        }
        released(host)
        host.release()
        changed()
    }

    func perform(_ effects: [Effect]) {
        for effect in effects {
            switch effect {
            case let .unload(id): discard(id)
            case let .load(id): ensure(id)
            case let .navigate(id, url): hosts[id]?.load(url)
            case let .recreate(id): recreate(id)
            case let .reblock(id):
                for host in hosts.values where id == nil || host.id == id {
                    host.reapplyBlocking()
                }
            }
        }
    }

    var liveIDs: Set<TabID> { Set(hosts.keys) }

    var playing: [TabHost] { hosts.values.filter(\.audible) }

    /// What a page would lose if it slept: typed text, a call, a film in full screen, a download.
    var busy: [TabHost] { hosts.values.filter(\.isBusy) }

    var live: [TabHost] { Array(hosts.values) }

    func recreate(_ id: TabID) {
        guard hosts[id] != nil else { return }
        discard(id)
        ensure(id)
    }

    func detached(url: URL, forExtensions: Bool = false) -> TabHost {
        let host = TabHost(
            id: .fresh(),
            url: url,
            store: store,
            downloads: downloads,
            pool: pool,
            boosts: boosts,
            filters: filters,
            extensions: forExtensions ? extensions.controller : nil,
            trust: trust
        )
        host.signIn = signIn
        host.popup = { [weak self] configuration, _ in self?.popupWindow(configuration) }
        host.load(url)
        return host
    }

    func detached(configuration: WKWebViewConfiguration) -> TabHost {
        let host = TabHost(
            id: .fresh(),
            configuration: Self.owned(configuration),
            url: nil,
            store: store,
            downloads: downloads,
            boosts: boosts,
            filters: filters,
            isPrivate: false,
            trust: trust
        )
        host.signIn = signIn
        return host
    }
}
