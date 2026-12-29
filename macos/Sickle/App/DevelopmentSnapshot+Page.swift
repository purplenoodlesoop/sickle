#if DEBUG
    import AppKit
    import WebKit

    extension DevelopmentSnapshot {
        static func pageExtras(
            _ environment: [String: String],
            in window: BrowserWindowController,
            context: AppContext,
            prefix: String
        ) async {
            await pipExtras(in: window, context: context, prefix: prefix)
            await signIn(window, context, prefix: prefix)
            if let text = environment[linkVariable] {
                window.page.showLink(URL(string: text))
                try? await Task.sleep(for: .milliseconds(300))
            }
            if let text = environment[loadingVariable], let url = URL(string: text),
               let webView = window.page.focusedWebView,
               let frame = window.window?.contentView?.superview
            {
                webView.load(URLRequest(url: url))
                try? await Task.sleep(for: .milliseconds(250))
                captureView(frame, to: URL(fileURLWithPath: prefix + "-loading.png"))
                try? await Task.sleep(for: .seconds(6))
            }
        }

        /// Opens find on `SICKLE_SNAPSHOT_FIND`'s query, or steps to the next match.
        static func findStep(_ step: String, in window: BrowserWindowController) {
            guard step == "find" else { return window.findAgain(backwards: false) }
            window.showFind()
            ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_FIND"]
                .map { window.findBar.use($0) }
        }

        static func pipExtras(
            in window: BrowserWindowController,
            context: AppContext,
            prefix: String
        ) async {
            let environment = ProcessInfo.processInfo.environment
            if environment[pipVariable] != nil, let tab = window.selectedTab,
               let host = context.registry.host(tab.id)
            {
                if let other = window.space?.tabs.first(where: { $0.id != tab.id }) {
                    context.store.dispatch(.tab(.select(other.id, at: Date())))
                    try? await Task.sleep(for: .seconds(1))
                }
                if environment["SICKLE_SNAPSHOT_PIP_FRAMES"] != nil {
                    return await pipFrames(window, context, host, back: tab.id, prefix)
                }
                if context.pictureInPicture.panel == nil { context.pictureInPicture.open(host) }
                try? await Task.sleep(for: .seconds(2))
                if let panel = context.pictureInPicture.panel, let content = panel.contentView {
                    panel.setPlaying(true)
                    (content as? PipStage)?.controls.reveal(true)
                    try? await Task.sleep(for: .milliseconds(300))
                    captureView(content, to: URL(fileURLWithPath: prefix + "-pip.png"))
                    NSLog(
                        "snapshot: pip frame %@",
                        NSStringFromRect(content.window?.frame ?? .zero)
                    )
                    let shown = try? await host.webView.evaluateJavaScript(
                        pipProbe, in: nil, contentWorld: PageScripts.world
                    )
                    NSLog("snapshot: pip video %@", String(describing: shown))
                    captureWindow(panel, to: URL(fileURLWithPath: prefix + "-pip-screen0.png"))
                    if let style = environment["SICKLE_SNAPSHOT_PIP_STYLE"] {
                        let restyle =
                            "document.querySelector('video[data-sickle-pip]').style.cssText"
                                + " += ';\(style)';"
                        _ = try? await host.webView.evaluateJavaScript(
                            restyle, in: nil, contentWorld: PageScripts.world
                        )
                        try? await Task.sleep(for: .seconds(1))
                        captureWindow(panel, to: URL(fileURLWithPath: prefix + "-pip-screen1.png"))
                    }
                    await pipScaled(panel, host: host, content: content, prefix: prefix)
                }
            }
        }

        /// Records what the screen shows while a page goes into picture-in-picture and
        /// back: the panel's and then the window's on-screen pixels about every frame,
        /// with the alpha that decides whether anything of the page is seen.
        static func pipFrames(
            _ window: BrowserWindowController,
            _ context: AppContext,
            _ host: TabHost,
            back: TabID,
            _ prefix: String
        ) async {
            if context.pictureInPicture.panel == nil { context.pictureInPicture.open(host) }
            for frame in 0 ..< 90 {
                guard let panel = context.pictureInPicture.panel else { break }
                let name = prefix + "-in-\(frame)-a\(Int(panel.alphaValue * 100)).png"
                captureWindow(panel, to: URL(fileURLWithPath: name))
                try? await Task.sleep(for: .milliseconds(16))
            }
            try? await Task.sleep(for: .seconds(2))
            context.store.dispatch(.tab(.select(back, at: Date())))
            guard let main = window.window else { return }
            for frame in 0 ..< 30 {
                let alpha = Int(host.webView.alphaValue * 100)
                let shown = host.webView.window === main
                let name = prefix + "-out-\(frame)-a\(alpha)-\(shown ? "tab" : "away").png"
                captureWindow(main, to: URL(fileURLWithPath: name))
                try? await Task.sleep(for: .milliseconds(16))
            }
        }

        static let pipProbe = """
            (() => { const v = document.querySelector('video[data-sickle-pip]');
              if (!v) return 'no pinned video';
              const r = v.getBoundingClientRect();
              return [r.x, r.y, r.width, r.height, innerWidth, innerHeight,
                getComputedStyle(v).position, v.paused, v.videoWidth, v.videoHeight,
                document.querySelectorAll('video').length].join(' '); })()
        """

        static func pipScaled(
            _ panel: PipPanel,
            host: TabHost,
            content: NSView,
            prefix: String
        ) async {
            let environment = ProcessInfo.processInfo.environment
            if let factor = environment["SICKLE_SNAPSHOT_PIP_SCALE"].flatMap(Double.init) {
                panel.scale(by: factor)
                try? await Task.sleep(for: .seconds(1))
                let again = try? await host.webView.evaluateJavaScript(
                    pipProbe, in: nil, contentWorld: PageScripts.world
                )
                NSLog(
                    "snapshot: pip scaled %@ video %@ webview %@",
                    NSStringFromRect(panel.frame), String(describing: again),
                    NSStringFromRect(host.webView.frame)
                )
                captureView(content, to: URL(fileURLWithPath: prefix + "-pip-scaled.png"))
                captureWindow(panel, to: URL(fileURLWithPath: prefix + "-pip-screen.png"))
            }
        }

        static func peek(
            _ environment: [String: String],
            in window: BrowserWindowController,
            prefix: String
        ) async {
            guard let text = environment[peekVariable], let url = URL(string: text) else { return }
            window.openPeek(url)
            try? await Task.sleep(for: .milliseconds(50))
            if let frame = window.window?.contentView?.superview {
                captureView(frame, to: URL(fileURLWithPath: prefix + "-peek-opening.png"))
            }
            try? await Task.sleep(for: .seconds(4))
            if let webView = window.peekWebView {
                capturePage(webView, to: URL(fileURLWithPath: prefix + "-peek.png"))
            }
        }
    }

    extension DevelopmentSnapshot {
        static func extensionExtras(in window: BrowserWindowController, context: AppContext) {
            if let key = ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_COMMAND"],
               let event = NSEvent.keyEvent(
                   with: .keyDown, location: .zero, modifierFlags: [.command, .shift],
                   timestamp: 0, windowNumber: 0, context: nil, characters: key.uppercased(),
                   charactersIgnoringModifiers: key, isARepeat: false, keyCode: 0
               )
            {
                let done = context.extensions.perform(event)
                NSLog("snapshot: extension command performed=%d", done ? 1 : 0)
            }
            NSLog(
                "snapshot: extension shortcuts %@",
                context.extensions.shortcutViews.map { "\($0.action)=\($0.key ?? "")" }
            )
            if let host = window.selectedTab.flatMap({ context.registry.host($0.id) }) {
                NSLog("snapshot: extension menu items %@", host.extensionMenuItems.map(\.title))
            }
        }
    }
#endif

#if DEBUG
    import AppKit

    extension DevelopmentSnapshot {
        /// Records the window and the picture-in-picture panel about every frame for
        /// half a second each time Sickle is left or returned to, as when switching to
        /// another app and back.
        static func watchActivation(context: AppContext) {
            guard let prefix = ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_WATCH"]
            else { return }
            var round = 0
            let center = NotificationCenter.default
            for name in [
                NSApplication.didResignActiveNotification,
                NSApplication.didBecomeActiveNotification,
            ] {
                let tag = name == NSApplication.didBecomeActiveNotification ? "in" : "out"
                _ = center.addObserver(forName: name, object: nil, queue: .main) { _ in
                    MainActor.assumeIsolated {
                        round += 1
                        let this = round
                        Task { @MainActor in
                            for frame in 0 ..< 32 {
                                let base = "\(prefix)-\(this)\(tag)-\(frame)"
                                if let panel = context.pictureInPicture.panel {
                                    let alpha = Int(panel.alphaValue * 100)
                                    captureWindow(
                                        panel, to: URL(fileURLWithPath: base + "-pip\(alpha).png")
                                    )
                                }
                                if let main = context.windows.current?.window {
                                    captureWindow(main, to: URL(fileURLWithPath: base + "-win.png"))
                                }
                                try? await Task.sleep(for: .milliseconds(16))
                            }
                        }
                    }
                }
            }
        }
    }
#endif
