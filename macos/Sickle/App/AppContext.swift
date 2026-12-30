import Foundation

final class AppContext {
    let store: AppStore
    let registry: TabRegistry
    let downloads: Downloads
    let icons: IconCache
    let windows: WindowManager
    let facts: FactsReporter
    let boosts: BoostStore
    let filters: FilterLists
    let extensions: ExtensionStore
    private(set) lazy var extensionHost = ExtensionHost(context: self)
    private(set) lazy var extensionSync = ExtensionSync(context: self)
    let translator = Translator()
    let pictureInPicture = PictureInPicture()
    let selfUpdate = SelfUpdate()
    private(set) lazy var standings = StandingReporter(store: store) { [weak self] in
        self?.standing
    }

    private(set) lazy var plays = PlayWatch { [weak self] in self?.standings.changed() }
    let notifications = NotificationHost()
    let overlay = OverlayController()
    var shortcuts: Shortcuts?
    private(set) var lastPlaying: TabID?
    private let power = Power()
    private lazy var mediaKeys = MediaKeys { [weak self] action in
        guard let self, let id = lastPlaying else { return }
        SleepWatch.log.notice("system sent \(action, privacy: .public)")
        if action == "play" || action == "toggle", sleep.guarding,
           registry.host(id)?.audible != true
        {
            SleepWatch.log.notice("ignored \(action, privacy: .public) just after wake")
            return
        }
        registry.host(id)?.control(action)
    }

    let sleep = SleepWatch()
    private let stalls = StallWatch()

    init(profile: Profile) {
        store = AppStore(profile: profile)
        downloads = Downloads()
        icons = IconCache(profile: profile)
        boosts = BoostStore(profile: profile)
        filters = FilterLists(profile: profile)
        extensions = ExtensionStore(profile: profile)
        registry = TabRegistry(
            store: store, downloads: downloads, boosts: boosts, filters: filters,
            extensions: extensions, trust: SessionTrust(profile: profile),
            sessions: SessionStore(profile: profile)
        )
        windows = WindowManager()
        facts = FactsReporter(registry: registry, icons: icons, store: store)
        windows.attach(self)
        wireExtensions()
        store.effects = { [weak self] in self?.registry.perform($0) }
        registry.perform(store.state.shownTabs.ordered.map(Effect.load))
        wireRefresh()
        _ = store.observe { [weak self] _, _ in self?.facts.changed() }
        facts.changed()
        wireLinkHover()
        wireNotifications()
        wirePictureInPicture()
        wireSelfUpdate()
        icons.warm(
            store.state.spaces.flatMap(\.tabs).compactMap(\.iconUrl)
                + store.state.favorites.compactMap(\.iconUrl)
        )
        registry.mediaChanged = { [weak self] host in self?.mediaChanged(host) }
        power.changed = { [weak self] in self?.tick(at: Date()) }
        wireSleep()
        stalls.start()
        registry.zapped = { [weak self] host, selector in self?.zap(selector, on: host) }
        boosts.changed = { [weak self] in
            self?.registry.reapplyBoosts()
            self?.windows.controllers.forEach { $0.boostsChanged() }
        }
        filters.changed = { [weak self] in self?.registry.applyBlocking() }
        filters.start()
        wireTranslation()
    }

    private func zap(_ selector: String, on host: TabHost) {
        guard let url = host.webView.url,
              var files = boosts.forSite(url, creating: true) else { return }
        files.manifest.zaps.append(selector)
        boosts.save(files)
    }

    private func mediaChanged(_ host: TabHost) {
        holdAfterSleep(host)
        if host.audible {
            lastPlaying = host.id
        } else if lastPlaying == host.id {
            lastPlaying = registry.playing.first?.id
        }
        pictureInPicture.mediaChanged(host)
        let current = lastPlaying.flatMap { registry.host($0) }
        mediaKeys.update(
            playing: current?.audible ?? false,
            title: current?.media.title ?? ""
        )
        refreshWindows()
    }

    func refreshWindows() {
        facts.changed()
        standings.changed()
        windows.controllers.forEach { $0.refresh() }
    }

    func iconFound(_ candidates: [URL], for tab: TabID) {
        Task { [weak self] in
            guard let self else { return }
            var found: URL?
            for url in candidates where found == nil {
                if await icons.ensure(url) { found = url }
            }
            store.dispatch(.tab(.icon(tab, found)))
        }
    }

    func pictureInPictureAllowed(_ id: TabID) -> Bool {
        guard let host = store.state.tab(id)?.url.host() else { return true }
        return !store.state.settings.pictureInPictureOff.contains(host)
    }

    @discardableResult
    func open(_ url: URL, in space: SpaceID?, select: Bool = true) -> TabID? {
        let active = store.state.session.activeSpace.flatMap { store.state.space($0) }
        let target = space ?? windows.standard?.spaceID
            ?? (active?.isPrivate == false ? active?.id : nil)
            ?? store.state.liveSpaces.first?.id
        guard let target else { return nil }
        let tab = Tab(url: url, at: Date())
        store.dispatch(.tab(.open(tab, in: target, select: select)))
        return tab.id
    }

    func openExternal(_ url: URL, sourceApp: String?, inFront: Bool) {
        let routed = Router(state: store.state)
            .route(url, sourceApp: sourceApp, from: windows.standard?.spaceID, allowLittle: true)
        let isLittle = routed.flatMap { $0.byRule ? $0.littleWindow : nil }
            ?? (store.state.settings.externalLinks == .littleWindow)
        if isLittle {
            windows.openLittle(url, sourceApp: sourceApp, focusing: inFront)
            return
        }
        if inFront { windows.comeForward() }
        if let routed, routed.byRule {
            place(url, as: routed, sourceApp: sourceApp)
        } else {
            open(url, in: windows.standard?.spaceID)
        }
    }

    func openRouted(_ url: URL, sourceApp: String?, allowLittle: Bool) {
        let routed = Router(state: store.state)
            .route(
                url,
                sourceApp: sourceApp,
                from: windows.standard?.spaceID,
                allowLittle: allowLittle
            )
        guard let routed else { return }
        place(url, as: routed, sourceApp: sourceApp)
    }

    func openFromPage(_ url: URL, in space: SpaceID, select: Bool = true) {
        let routed = store.state.settings.rulesWithinSpace
            ? Router(state: store.state).route(url, sourceApp: nil, from: space, allowLittle: true)
            : nil
        if let routed, routed.byRule {
            place(url, as: routed, sourceApp: nil)
        } else {
            open(url, in: space, select: select)
        }
    }

    private func place(_ url: URL, as routed: Routed, sourceApp: String?) {
        if routed.littleWindow {
            windows.openLittle(url, sourceApp: sourceApp)
            return
        }
        let current = windows.standard?.spaceID
        let select = routed.space == current
        guard let id = open(url, in: routed.space, select: select) else { return }
        switch routed.tier {
        case .pinned:
            let slot: Slot = routed.folder.map { .folder($0) } ?? .root
            store.dispatch(.tab(.move(
                id,
                in: routed.space,
                to: Placement(slot: slot, index: .max)
            )))
        case .favorites:
            store.dispatch(.tab(.favorite(id)))
        case .today:
            break
        }
        if routed.byRule, routed.space != current, let window = windows.current,
           let name = store.state.space(routed.space)?.name
        {
            window.showToast("Opened in \(name)", undo: (id, current))
        }
    }

    func undoRoute(_ id: TabID, into space: SpaceID?) {
        guard let space else { return }
        store.dispatch(.tab(.moveToSpace(id, space)))
        store.dispatch(.tab(.select(id, at: Date())))
    }
}

extension AppContext {
    func tick(at now: Date) {
        store.dispatch(.archive(.tick(
            at: now,
            live: registry.liveIDs,
            playing: Set(registry.live.filter(\.isPlaying).map(\.id)),
            holding: Set(registry.busy.map(\.id)),
            constrained: Power.constrained,
            strain: registry.memory.strain(of: registry.hosts, at: now)
        )))
        refreshWindows()
    }
}
