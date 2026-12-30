#if DEBUG
    import AppKit
    import FlutterMacOS
    import WebKit

    extension DevelopmentSnapshot {
        static func install(_ link: String, context: AppContext) async {
            let failure = await context.extensions.install(link: link)
            NSLog("snapshot: install %@ -> %@", link, failure ?? "ok")
            try? await Task.sleep(for: .seconds(4))
            NSLog("snapshot: extensions %@", String(describing: context.extensions.views()))
            NSLog("snapshot: errors %@", String(describing: context.extensions.loadErrors))
        }

        static func switchTab(
            in window: BrowserWindowController,
            context: AppContext
        ) async {
            guard let space = window.space,
                  let other = space.tabs.first(where: { $0.id != space.selected }) else { return }
            context.store.dispatch(.tab(.select(other.id, at: Date())))
            try? await Task.sleep(for: .seconds(3))
            let playing = context.registry.playing.map { "\($0.id.rawValue):\($0.media)" }
            NSLog("snapshot: playing after switch \(playing)")
        }

        static func performCommand(_ environment: [String: String], context: AppContext) async {
            logStores(environment)
            await sendKey(environment, context: context)
            if let raw = environment["SICKLE_SNAPSHOT_PERFORM"],
               let command = Command(rawValue: raw),
               let window = context.windows.current, let prefix = environment["SICKLE_SNAPSHOT"]
            {
                CommandRunner(window: window).perform(command)
                var elapsed = 0
                for wait in [40, 80, 100, 120, 180] {
                    try? await Task.sleep(for: .milliseconds(wait))
                    elapsed += wait
                    captureFlutter(
                        window.sidebarView,
                        to: URL(fileURLWithPath: prefix + "-perform-\(elapsed).png")
                    )
                }
            }
        }

        static func typeQuery(_ environment: [String: String], context: AppContext) async {
            await performCommand(environment, context: context)
            if let query = environment[queryVariable] {
                let channel = FlutterMethodChannel(
                    name: "sickle/snapshot." + FlutterHost.suffix(of: context.overlay.flutter),
                    binaryMessenger: FlutterHost.shared.messenger
                )
                channel.invokeMethod("query", arguments: query)
                try? await Task.sleep(for: .seconds(2))
                if let steps = environment["SICKLE_SNAPSHOT_MOVE"].flatMap(Int.init) {
                    channel.invokeMethod("move", arguments: steps)
                    try? await Task.sleep(for: .milliseconds(300))
                }
                if environment[runVariable] != nil {
                    channel.invokeMethod("run", arguments: nil)
                    if let wait = environment["SICKLE_SNAPSHOT_RUN_CAPTURE_MS"].flatMap(Int.init) {
                        try? await Task.sleep(for: .milliseconds(wait))
                        captureFlutter(
                            context.windows.current?.sidebarView ?? context.overlay.flutter,
                            to: URL(fileURLWithPath: prefixPath + "-sidebar-after-run.png")
                        )
                        if let frame = context.windows.current?.window?.contentView {
                            captureView(
                                frame,
                                to: URL(fileURLWithPath: prefixPath + "-window-after-run.png")
                            )
                        }
                    }
                    try? await Task.sleep(for: .seconds(3))
                    if let space = context.windows.current?.space {
                        NSLog(
                            "snapshot: pinned %@ today %@",
                            String(describing: space.pinned.allTabs.map(\.displayTitle)),
                            String(describing: space.today.allTabs.map(\.displayTitle))
                        )
                    }
                    let key = String(describing: NSApp.keyWindow)
                    NSLog("snapshot: little windows \(context.windows.little.count), key \(key)")
                }
            }
        }

        static func openRequested(context: AppContext) {
            for text in ProcessInfo.processInfo.environment["SICKLE_OPEN"]?
                .split(separator: " ") ?? []
            {
                URL(string: String(text)).map { context.openExternal(
                    $0,
                    sourceApp: "app.sickle.open",
                    inFront: true
                ) }
            }
        }

        static func capture(
            _ window: BrowserWindowController,
            context: AppContext,
            prefix: String
        ) {
            captureFlutter(window.sidebarView, to: URL(fileURLWithPath: prefix + "-sidebar.png"))
            if let frame = window.window?.contentView?.superview {
                captureView(frame, to: URL(fileURLWithPath: prefix + "-window.png"))
            }
            if let main = window.window {
                captureWindow(main, to: URL(fileURLWithPath: prefix + "-screen.png"))
            }
            if context.overlay.attachedTo != nil || context.overlay.attachedLittle != nil
                || context.overlay.standalone
            {
                captureFlutter(
                    context.overlay.flutter,
                    to: URL(fileURLWithPath: prefix + "-overlay.png")
                )
            }
            if let privateWindow = context.windows.privateWindow {
                captureFlutter(
                    privateWindow.sidebarView,
                    to: URL(fileURLWithPath: prefix + "-private-sidebar.png")
                )
                if let webView = privateWindow.page.focusedWebView {
                    capturePage(webView, to: URL(fileURLWithPath: prefix + "-private.png"))
                }
            }
            for (index, webView) in window.page.current.enumerated() {
                let suffix = index == 0 ? "-page.png" : "-page-\(index + 1).png"
                capturePage(webView, to: URL(fileURLWithPath: prefix + suffix))
            }
            if let content = context.windows.little.first?.window?.contentView {
                captureView(content, to: URL(fileURLWithPath: prefix + "-little-window.png"))
                if let little = content.subviews.compactMap({ $0 as? WKWebView }).first {
                    capturePage(little, to: URL(fileURLWithPath: prefix + "-little.png"))
                }
            }
        }

        static func captureFlutter(_ view: FlutterViewController, to url: URL) {
            let channel = FlutterMethodChannel(
                name: "sickle/snapshot." + FlutterHost.suffix(of: view),
                binaryMessenger: FlutterHost.shared.messenger
            )
            channel.invokeMethod("capture", arguments: nil) { result in
                MainActor.assumeIsolated {
                    guard let bytes = result as? FlutterStandardTypedData else {
                        NSLog("snapshot: sidebar returned %@", String(describing: result))
                        return
                    }
                    write(bytes.data, to: url)
                }
            }
        }

        typealias WindowImage = @convention(c) (CGRect, UInt32, UInt32, UInt32)
            -> Unmanaged<CGImage>?

        static func captureWindow(_ window: NSWindow, to url: URL) {
            guard let symbol = dlsym(
                UnsafeMutableRawPointer(bitPattern: -2),
                "CGWindowListCreateImage"
            )
            else { return }
            let capture = unsafeBitCast(symbol, to: WindowImage.self)
            guard let image = capture(.null, 1 << 3, UInt32(window.windowNumber), 1 << 3)?
                .takeRetainedValue() else { return }
            let rep = NSBitmapImageRep(cgImage: image)
            guard let png = rep.representation(using: .png, properties: [:]) else { return }
            write(png, to: url)
        }

        static func captureView(_ view: NSView, to url: URL) {
            guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
            if let layer = view.layer, let context = NSGraphicsContext(bitmapImageRep: rep) {
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = context
                (layer.presentation() ?? layer).render(in: context.cgContext)
                NSGraphicsContext.restoreGraphicsState()
            } else {
                view.cacheDisplay(in: view.bounds, to: rep)
            }
            guard let png = rep.representation(using: .png, properties: [:]) else { return }
            write(png, to: url)
        }

        static func capturePage(_ webView: WKWebView, to url: URL) {
            webView.takeSnapshot(with: nil) { image, error in
                MainActor.assumeIsolated {
                    guard
                        let tiff = image?.tiffRepresentation,
                        let png = NSBitmapImageRep(data: tiff)?
                        .representation(using: .png, properties: [:])
                    else {
                        NSLog(
                            "snapshot: page %@",
                            error?.localizedDescription ?? "returned no image"
                        )
                        return
                    }
                    write(png, to: url)
                }
            }
        }

        static func write(_ data: Data, to url: URL) {
            do {
                try data.write(to: url)
                NSLog("snapshot: written %@", url.path)
            } catch {
                NSLog("snapshot: %@", error.localizedDescription)
            }
        }
    }
#endif
