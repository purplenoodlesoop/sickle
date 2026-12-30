import AppKit
import WebKit

final class TabHost: NSObject {
    let id: TabID
    let webView: WKWebView
    var loading = false
    var media = MediaState.silent
    var frameMedia: [String: MediaState] = [:]
    var mediaChanged: (TabHost) -> Void = { _ in }
    var progressReported: (TabHost, TabHost.Playback) -> Void = { _, _ in }
    var loadingChanged: (TabHost) -> Void = { _ in }
    var iconFound: (TabHost, [URL]) -> Void = { _, _ in }
    let store: AppStore
    let downloads: Downloads
    let boosts: BoostStore?
    let filters: FilterLists?
    let bornAt = Date()
    var zapped: (TabHost, String) -> Void = { _, _ in }
    var translationBatch: (TabHost, Int, [String], Int) -> Void = { _, _, _, _ in }
    var popup: ((WKWebViewConfiguration, URL?) -> WKWebView?)?
    var closedByPage: () -> Void = {}
    var extensionWindow: (TabHost) -> BrowserWindowController? = { _ in nil }
    var hostingLittle: (TabHost) -> LittleWindowController? = { _ in nil }
    var activateRequested: (TabHost) -> Void = { _ in }
    var closeRequested: (TabHost) -> Void = { _ in }
    var duplicateRequested: (TabHost, Bool) async -> TabHost? = { _, _ in nil }
    var tabChanged: (TabHost, WKWebExtension.TabChangedProperties) -> Void = { _, _ in }
    var storeRequest: (TabHost, [String: Any], @escaping ([String: Any]) -> Void) -> Void =
        { _, _, reply in reply(["error": "Unavailable"]) }
    let isPrivate: Bool
    let trust: SessionTrust
    var pendingTrust: PendingTrust?
    var linkHovered: (TabHost, URL?) -> Void = { _, _ in }
    var scrollY: Double = 0
    var pendingScroll: Double?
    var appliedBoosts: [String] = []
    var appliedLists: [WKContentRuleList] = []
    var observations: [NSKeyValueObservation] = []
    weak var opener: TabHost?
    weak var signIn: SignIn?
    var translating = false {
        didSet { if translating != oldValue { loadingChanged(self) } }
    }

    var zapping = false
    /// The frames of the page that hold typed text.
    var typedFrames: Set<String> = []
    var holdingInput = false {
        didSet { if holdingInput != oldValue { loadingChanged(self) } }
    }

    var capturing: Bool {
        webView.cameraCaptureState != .none || webView.microphoneCaptureState != .none
    }

    var crashed = false
    var crashes: [Date] = []
    var navigationGuard = NavigationGuard()
    var zoomedHost: String?
    static var pageSize = CGSize(width: 1200, height: 800)
    static let frameLimit = 32

    static let handlers = [
        MediaScript.handler, TranslateScript.handler, ScrollScript.handler, FormScript.handler,
        SignInScript.handler,
    ]

    var audible: Bool { media.playing && !media.muted }
    var sound: SoundWatch?

    convenience init(
        id: TabID,
        url: URL,
        store: AppStore,
        downloads: Downloads,
        pool: WKProcessPool,
        autoplay: Bool = false,
        boosts: BoostStore? = nil,
        filters: FilterLists? = nil,
        dataStore: WKWebsiteDataStore? = nil,
        extensions: WKWebExtensionController? = nil,
        trust: SessionTrust
    ) {
        self.init(
            id: id,
            configuration: Self.configuration(pool: pool, autoplay: autoplay, dataStore: dataStore),
            url: url,
            store: store,
            downloads: downloads,
            boosts: boosts,
            filters: filters,
            isPrivate: dataStore != nil,
            extensions: extensions,
            trust: trust
        )
    }

    init(
        id: TabID,
        configuration: WKWebViewConfiguration,
        url: URL?,
        store: AppStore,
        downloads: Downloads,
        boosts: BoostStore?,
        filters: FilterLists?,
        isPrivate: Bool,
        extensions: WKWebExtensionController? = nil,
        trust: SessionTrust
    ) {
        self.id = id
        self.trust = trust
        self.store = store
        self.downloads = downloads
        self.boosts = boosts
        self.filters = filters
        self.isPrivate = isPrivate
        if let extensions, !isPrivate, configuration.webExtensionController == nil {
            configuration.webExtensionController = extensions
        }
        for script in Self.baseScripts {
            configuration.userContentController.addUserScript(script)
        }
        let page = PageView(
            frame: CGRect(origin: .zero, size: Self.pageSize),
            configuration: configuration
        )
        webView = page
        super.init()
        page.extensionMenuItems = { [weak self] in self?.extensionMenuItems ?? [] }
        let controller = configuration.userContentController
        for name in Self.handlers {
            controller.add(ScriptMessageProxy(self), contentWorld: PageScripts.world, name: name)
        }
        controller.addScriptMessageHandler(
            ReplyMessageProxy(self), contentWorld: PageScripts.world, name: StoreScript.handler
        )
        controller.addScriptMessageHandler(
            ReplyMessageProxy(self), contentWorld: BoostScript.world, name: BoostScript.loadHandler
        )
        applyBlocking(for: url ?? URLGuess.blank)
        webView.isInspectable = true
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsMagnification = true
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.customUserAgent = UserAgent.safari
        webView.alphaValue = 0
        page.openInBackground = { [weak self] link in self?.openLink(link, background: true) }
        observe()
    }

    func paintBehind(_ color: NSColor) {
        webView.underPageBackgroundColor = color
    }

    func revealOnce() {
        guard webView.alphaValue < 1 else { return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.12
            context.timingFunction = Motion.out
            webView.animator().alphaValue = 1
        }
    }

    func load(_ url: URL) {
        webView.open(url)
    }

    private static func configuration(
        pool: WKProcessPool,
        autoplay: Bool,
        dataStore: WKWebsiteDataStore?
    ) -> WKWebViewConfiguration {
        let configuration = WKWebViewConfiguration()
        configuration.processPool = pool
        configuration.websiteDataStore = dataStore ?? DataStores.shared
        configuration.mediaTypesRequiringUserActionForPlayback = autoplay ? [] : .all
        configuration.upgradeKnownHostsToHTTPS = true
        configuration.preferences.isElementFullscreenEnabled = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.preferences.isFraudulentWebsiteWarningEnabled = false
        configuration.preferences.setValue(true, forKey: "needsSiteSpecificQuirks")
        return configuration
    }

    static let baseScripts = [
        PageScripts.script(MediaScript.source, at: .atDocumentStart, mainFrameOnly: false),
        PageScripts.script(ScrollScript.source, at: .atDocumentStart, mainFrameOnly: true),
        PageScripts.script(FormScript.source, at: .atDocumentStart, mainFrameOnly: false),
        PageScripts.script(SignInScript.source, at: .atDocumentStart, mainFrameOnly: false),
        PageScripts.script(StoreScript.source, at: .atDocumentEnd, mainFrameOnly: true),
        BoostScript.loader,
    ]

    func release() {
        signIn?.closeOffer(of: self)
        webView.stopLoading()
        stopZapPicker()
        let controller = webView.configuration.userContentController
        for name in Self.handlers {
            controller.removeScriptMessageHandler(forName: name, contentWorld: PageScripts.world)
        }
        controller.removeScriptMessageHandler(
            forName: StoreScript.handler, contentWorld: PageScripts.world
        )
        controller.removeScriptMessageHandler(
            forName: BoostScript.loadHandler, contentWorld: BoostScript.world
        )
        webView.removeFromSuperview()
    }

    func restorePendingScroll() {
        guard let y = pendingScroll else { return }
        pendingScroll = nil
        scrollY = y
        webView.evaluateJavaScript("window.scrollTo(0, \(y))", in: nil, in: PageScripts.world)
    }
}
