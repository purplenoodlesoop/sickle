#if DEBUG
    import AppKit
    import FlutterMacOS
    import WebKit

    enum DevelopmentSnapshot {
        private static let variable = "SICKLE_SNAPSHOT"
        private static let delayVariable = "SICKLE_SNAPSHOT_AFTER"
        private static let showVariable = "SICKLE_SNAPSHOT_SHOW"
        static let queryVariable = "SICKLE_SNAPSHOT_QUERY"
        static let runVariable = "SICKLE_SNAPSHOT_RUN"
        static let peekVariable = "SICKLE_SNAPSHOT_PEEK"
        private static let translateVariable = "SICKLE_SNAPSHOT_TRANSLATE"
        private static let hoverVariable = "SICKLE_SNAPSHOT_HOVER"
        private static let thenHoverVariable = "SICKLE_SNAPSHOT_THEN_HOVER"
        private static let evalVariable = "SICKLE_SNAPSHOT_EVAL"
        private static let urlVariable = "SICKLE_SNAPSHOT_URL"
        static let linkVariable = "SICKLE_SNAPSHOT_LINK"
        static let pipVariable = "SICKLE_SNAPSHOT_PIP"
        static let loadingVariable = "SICKLE_SNAPSHOT_LOADING"
        private static let switchVariable = "SICKLE_SNAPSHOT_SWITCH"
        private static let installVariable = "SICKLE_SNAPSHOT_INSTALL"
        private static let extensionVariable = "SICKLE_SNAPSHOT_EXTENSION"
        private static let popupEvalVariable = "SICKLE_SNAPSHOT_POPUP_EVAL"
        static var prefixPath = ""

        static func scheduleIfRequested(context: AppContext) {
            let environment = ProcessInfo.processInfo.environment
            guard let prefix = environment[variable] else { return }
            prefixPath = prefix
            let delay = environment[delayVariable].flatMap(Double.init) ?? 5
            answerSheet(environment, context: context)
            if let spec = environment["SICKLE_SNAPSHOT_EXT_OFF"] {
                let parts = spec.split(separator: ":").map(String.init)
                let state = context.extensions.toggleSite(parts[0], host: parts[1])
                NSLog(
                    "snapshot: extension %@ on %@ now %@",
                    parts[0],
                    parts[1],
                    String(describing: state)
                )
            }
            if let host = environment["SICKLE_SNAPSHOT_UNBLOCK"] {
                context.store.dispatch(.settings(.blocking(host: host, enabled: false)))
            }
            Task {
                try? await Task.sleep(for: .seconds(delay))
                guard let window = context.windows.current else { return }
                let opened = await openRequested(window, context: context, environment: environment)
                await prepare(window, context: context, environment: environment, prefix: prefix)
                try? await Task.sleep(for: .seconds(1))
                capture(window, context: context, prefix: prefix)
                try? await Task.sleep(for: .seconds(2))
                if let opened, environment["SICKLE_SNAPSHOT_KEEP"] == nil {
                    context.store.dispatch(.tab(.remove(opened)))
                }
            }
        }

        /// Presses the named button of the first sheet a window shows, such as a page's
        /// permission request, so the answer path runs as a click would run it.
        private static func answerSheet(_ environment: [String: String], context: AppContext) {
            guard let title = environment["SICKLE_SNAPSHOT_SHEET"] else { return }
            Task {
                for _ in 0 ..< 120 {
                    try? await Task.sleep(for: .milliseconds(250))
                    guard let sheet = context.windows.current?.window?.attachedSheet,
                          let button = buttons(in: sheet.contentView).first(where: {
                              $0.title == title
                          }) else { continue }
                    try? await Task.sleep(for: .milliseconds(500))
                    NSLog("snapshot: pressing %@ on sheet", title)
                    button.performClick(nil)
                    return
                }
            }
        }

        private static func openRequested(
            _ window: BrowserWindowController,
            context: AppContext,
            environment: [String: String]
        ) async -> TabID? {
            guard let text = environment[urlVariable], let url = URL(string: text),
                  let id = context.open(url, in: window.spaceID) else { return nil }
            try? await Task.sleep(for: .seconds(7))
            return id
        }

        private static func show(
            _ what: String?,
            in window: BrowserWindowController,
            context: AppContext
        ) {
            switch what {
            case "archive": window.toggleArchive()
            case "settings": window.toggleSettings()
            case "commandBar": window.focusCommandBar()
            case "address": window.focusCommandBar(query: window.selectedTab?.url.absoluteString)
            case "switcher": context.overlay.switcherStep(in: window, by: 1)
            case "drive": Task { await drive(window, context) }
            case "windows": Task { await driveWindows(context) }
            case "private": context.windows.openPrivate(url: window.selectedTab?.url)
            case "boosts": window.toggleBoosts()
            case "dismiss": context.overlay.dismiss()
            case "menu": window.selectedTab
                .map { window.host.tabMenu(id: $0.id.rawValue, top: 150) }
            case "toast": window.showToast("Link copied", undo: nil)
            case "find", "findNext": findStep(what ?? "", in: window)
            case "extension": popup(in: window, context: context)
            case "chrome":
                let content = window.window?.contentView
                let layer = content?.layer
                NSLog(
                    "snapshot: chrome content=%@ layer=%@ colors=%@ contents=%d opaque=%d",
                    String(describing: content.map { type(of: $0) }),
                    String(describing: layer.map { type(of: $0) }),
                    String(describing: window.gradientLayer?.colors),
                    layer?.contents != nil ? 1 : 0,
                    content?.isOpaque == true ? 1 : 0
                )
            case "little": context.overlay
                .openCommandBar(standaloneWith: window.host, space: window.spaceID)
            default: break
            }
        }

        private static func prepare(
            _ window: BrowserWindowController,
            context: AppContext,
            environment: [String: String],
            prefix: String
        ) async {
            if let link = environment[installVariable] {
                await install(link, context: context)
            }
            for step in environment[showVariable]?.split(separator: ",") ?? [] {
                show(String(step), in: window, context: context)
                try? await Task.sleep(for: .seconds(1))
            }
            if environment[translateVariable] != nil, let tab = window.selectedTab {
                context.translate(tab.id)
                try? await Task.sleep(for: .seconds(20))
            }
            await peek(environment, in: window, prefix: prefix)
            if let top = environment[hoverVariable].flatMap(Double.init),
               let tab = window.selectedTab
            {
                window.hover(tab: tab.id, rowTop: top)
                try? await Task.sleep(for: .seconds(2))
            }
            await evaluate(environment[evalVariable], in: window.page.focusedWebView)
            if environment[evalVariable] != nil {
                let cookies = await DataStores.shared.httpCookieStore.allCookies()
                NSLog(
                    "snapshot: sidebar %.0f cookies %d storage %@", window.sidebarWidth,
                    cookies.count, DataStores.generalStorage?.path ?? "default"
                )
            }
            await pageExtras(environment, in: window, context: context, prefix: prefix)
            if environment[switchVariable] != nil {
                await switchTab(in: window, context: context)
            }
            await typeQuery(environment, context: context)
            if let top = environment[thenHoverVariable].flatMap(Double.init),
               let tab = window.selectedTab
            {
                try? await Task.sleep(for: .seconds(1))
                window.hover(tab: tab.id, rowTop: top)
                try? await Task.sleep(for: .seconds(2))
            }
        }

        private static func evaluate(_ script: String?, in webView: WKWebView?) async {
            guard let script, let webView else { return }
            webView.callAsyncJavaScript(script, arguments: [:], in: nil, in: .page) { result in
                NSLog("snapshot: eval %@", String(describing: result))
            }
            try? await Task.sleep(for: .seconds(3))
        }

        private static func popup(in window: BrowserWindowController, context: AppContext) {
            extensionExtras(in: window, context: context)
            let wanted = ProcessInfo.processInfo.environment[extensionVariable]
            guard let record = context.extensions.ledger.extensions
                .first(where: { wanted == nil || $0.id == wanted }) else { return }
            let height = window.sidebarController?.view.bounds.height ?? 0
            window.host.extensionAction(id: record.id, x: 8, y: height - 70, width: 28, height: 26)
            Task {
                try? await Task.sleep(for: .seconds(3))
                let tab = window.selectedTab.flatMap { context.registry.host($0.id) }
                let action = context.extensions.context(record.id)?.action(for: tab)
                NSLog(
                    "snapshot: popup presents=%d shown=%d",
                    action?.presentsPopup == true ? 1 : 0,
                    action?.popupPopover?.isShown == true ? 1 : 0
                )
                let errors = context.extensions.context(record.id)?.errors ?? []
                NSLog(
                    "snapshot: context errors %@",
                    String(describing: errors.map { ($0 as NSError).userInfo })
                )
                if let webView = action?.popupWebView {
                    capturePage(webView, to: URL(fileURLWithPath: prefixPath + "-popup.png"))
                    if let script = ProcessInfo.processInfo.environment[popupEvalVariable] {
                        webView.callAsyncJavaScript(script, arguments: [:], in: nil, in: .page) {
                            NSLog("snapshot: popup eval %@", String(describing: $0))
                        }
                        try? await Task.sleep(for: .seconds(3))
                    }
                }
            }
        }
    }
#endif
