import AppKit
import WebKit

final class TabRegistry {
    struct Sleeping {
        var url: URL
        var state: Data
    }

    let store: AppStore
    let downloads: Downloads
    let boosts: BoostStore
    let filters: FilterLists
    let extensions: ExtensionStore
    let trust: SessionTrust
    let sessions: SessionStore
    let passwords = PasswordApps()
    private(set) lazy var signIn = SignIn(apps: passwords, trust: trust)
    let pool = PageProcesses.pool()
    let memory = MemoryWatch()
    var zapped: (TabHost, String) -> Void = { _, _ in }
    var translationBatch: (TabHost, Int, [String], Int) -> Void = { _, _, _, _ in }
    var hosts: [TabID: TabHost] = [:]
    private var privateStores: [SpaceID: WKWebsiteDataStore] = [:]
    private var slept: [TabID: Sleeping] = [:]
    private var sleptOrder: [TabID] = []
    static let sleptLimit = 40
    var mediaChanged: (TabHost) -> Void = { _ in }
    var progressReported: (TabHost, TabHost.Playback) -> Void = { _, _ in }
    var changed: () -> Void = {}
    var iconFound: (TabHost, [URL]) -> Void = { _, _ in }
    var linkHovered: (TabHost, URL?) -> Void = { _, _ in }
    var released: (TabHost) -> Void = { _ in }
    var extensionWindow: (TabID) -> BrowserWindowController? = { _ in nil }
    var activate: (TabID) -> Void = { _ in }
    var popupWindow: (WKWebViewConfiguration) -> WKWebView? = { _ in nil }
    var storeRequest: (TabHost, [String: Any], @escaping ([String: Any]) -> Void) -> Void =
        { _, _, reply in reply(["error": "Unavailable"]) }

    init(
        store: AppStore,
        downloads: Downloads,
        boosts: BoostStore,
        filters: FilterLists,
        extensions: ExtensionStore,
        trust: SessionTrust,
        sessions: SessionStore
    ) {
        self.store = store
        self.trust = trust
        self.sessions = sessions
        sessions.prune(keeping: store.state.tabIDs)
        passwords.start()
        self.downloads = downloads
        self.boosts = boosts
        self.filters = filters
        self.extensions = extensions
    }

    func host(_ id: TabID) -> TabHost? {
        hosts[id]
    }

    func isLive(_ id: TabID) -> Bool {
        hosts[id] != nil
    }

    @discardableResult
    func ensure(_ id: TabID) -> TabHost? {
        if let host = hosts[id] { return host }
        guard let tab = store.state.tab(id) else { return nil }
        let host = TabHost(
            id: id,
            url: tab.url,
            store: store,
            downloads: downloads,
            pool: pool,
            autoplay: store.state.settings.autoplayAllowed.contains(tab.url.host() ?? ""),
            boosts: boosts,
            filters: filters,
            dataStore: privateStore(for: id),
            extensions: extensions.controller,
            trust: trust
        )
        host.pendingScroll = tab.scrollY > 0 ? tab.scrollY : nil
        host.paintBehind(backdrop(of: id))
        wire(host)
        register(host)
        if let sleeping = forgetSleeping(id), sleeping.url == tab.url {
            host.webView.interactionState = sleeping.state
        } else if let saved = sessions.load(id), saved.url == tab.url {
            if let scroll = saved.scroll { host.pendingScroll = scroll > 0 ? scroll : nil }
            host.webView.interactionState = saved.state
        } else {
            host.load(tab.url)
        }
        announce(host)
        return host
    }

    private func register(_ host: TabHost) {
        let id = host.id
        host.popup = { [weak self] configuration, url in
            self?.popup(from: id, configuration: configuration, url: url)
        }
        host.closedByPage = { [weak self] in self?.store.dispatch(.tab(.remove(id))) }
        hosts[id] = host
    }

    private func announce(_ host: TabHost) {
        if !host.isPrivate {
            extensions.controller.didOpenTab(host)
        }
    }

    private func popup(from opener: TabID, configuration: WKWebViewConfiguration, url: URL?)
        -> WKWebView?
    {
        let space = store.state.space(containing: opener)
            ?? store.state.session.activeSpace.flatMap { store.state.space($0) }
        guard let space else { return nil }
        let tab = Tab(url: url ?? URLGuess.blank, at: Date())
        let host = TabHost(
            id: tab.id,
            configuration: Self.owned(configuration),
            url: nil,
            store: store,
            downloads: downloads,
            boosts: boosts,
            filters: filters,
            isPrivate: space.isPrivate,
            extensions: extensions.controller,
            trust: trust
        )
        host.opener = hosts[opener]
        wire(host)
        register(host)
        store.dispatch(.tab(.open(tab, in: space.id, select: true)))
        announce(host)
        return host.webView
    }

    static func owned(_ configuration: WKWebViewConfiguration) -> WKWebViewConfiguration {
        configuration.userContentController = WKUserContentController()
        return configuration
    }

    private func wire(_ host: TabHost) {
        host.signIn = signIn
        host.mediaChanged = { [weak self] host in self?.mediaChanged(host) }
        host.progressReported = { [weak self] host, state in self?.progressReported(host, state) }
        host.loadingChanged = { [weak self] _ in self?.changed() }
        host.iconFound = { [weak self] host, urls in self?.iconFound(host, urls) }
        host.linkHovered = { [weak self] host, url in self?.linkHovered(host, url) }
        host.zapped = { [weak self] host, selector in self?.zapped(host, selector) }
        host.translationBatch = { [weak self] host, start, texts, total in
            self?.translationBatch(host, start, texts, total)
        }
        host.extensionWindow = { [weak self] host in self?.extensionWindow(host.id) }
        host.activateRequested = { [weak self] host in self?.activate(host.id) }
        host.closeRequested = { [weak self] host in
            guard let self else { return }
            store.dispatch(.tab(.close(host.id, at: Date(), live: liveIDs)))
        }
        host.duplicateRequested = { [weak self] host, select in
            await self?.duplicate(host, select: select)
        }
        host.tabChanged = { [weak self] host, properties in
            guard let self, !host.isPrivate else { return }
            extensions.controller.didChangeTabProperties(properties, for: host)
        }
        host.storeRequest = { [weak self] host, body, reply in
            self?.storeRequest(host, body, reply)
        }
    }

    private func duplicate(_ host: TabHost, select: Bool) async -> TabHost? {
        guard let url = host.webView.url, let space = store.state.space(containing: host.id)
        else { return nil }
        let tab = Tab(url: url, at: Date())
        await store.send(.tab(.open(tab, in: space.id, select: select)))
        return ensure(tab.id)
    }

    private func backdrop(of id: TabID) -> NSColor {
        let theme = store.state.space(containing: id)?.theme
        let dark = theme?.appearance != .light
        return SpaceTheme.background(of: theme, dark: dark).color
    }

    private func privateStore(for id: TabID) -> WKWebsiteDataStore? {
        guard let space = store.state.space(containing: id), space.isPrivate else { return nil }
        if let existing = privateStores[space.id] { return existing }
        let fresh = WKWebsiteDataStore.nonPersistent()
        PageProcesses.report(fresh, to: memory)
        privateStores[space.id] = fresh
        return fresh
    }

    func forgetPrivateStore(of space: SpaceID) {
        privateStores[space] = nil
    }

    func remember(_ host: TabHost, as id: TabID? = nil, url: URL? = nil) {
        let id = id ?? host.id
        guard !host.isPrivate, let url = url ?? host.webView.url, url != URLGuess.blank,
              let state = host.webView.interactionState as? Data else { return }
        slept[id] = Sleeping(url: url, state: state)
        sessions.save(id, url: url, state: state, scroll: host.scrollY)
        sleptOrder.removeAll { $0 == id }
        sleptOrder.append(id)
        while sleptOrder.count > Self.sleptLimit {
            slept[sleptOrder.removeFirst()] = nil
        }
    }

    private func forgetSleeping(_ id: TabID) -> Sleeping? {
        sleptOrder.removeAll { $0 == id }
        return slept.removeValue(forKey: id)
    }
}
