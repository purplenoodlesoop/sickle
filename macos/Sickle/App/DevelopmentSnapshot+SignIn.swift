#if DEBUG
    import AppKit
    import WebKit

    extension DevelopmentSnapshot {
        /// A Mac with its screen locked gives no window the keyboard.
        static let standsInFront =
            ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_SIGNIN_FRONT"] != nil

        /// Clicks the field that the selector in SICKLE_SNAPSHOT_SIGNIN names, keeps a picture of
        /// what is offered there, picks the first with the keyboard and logs what the fields hold.
        /// SICKLE_SNAPSHOT_SIGNIN_ASIDE clicks so far right and down of its middle, as within a
        /// frame.
        static func signIn(
            _ window: BrowserWindowController,
            _ context: AppContext,
            prefix: String
        ) async {
            let environment = ProcessInfo.processInfo.environment
            guard let selector = environment["SICKLE_SNAPSHOT_SIGNIN"],
                  let page = window.page.focusedWebView, let shown = window.window,
                  let spot = await middle(of: selector, in: page) else { return }
            NSApp.activate()
            shown.makeKeyAndOrderFront(nil)
            shown.makeFirstResponder(page)
            try? await Task.sleep(for: .milliseconds(500))
            click(spot, in: page, of: shown)
            try? await Task.sleep(for: .seconds(3))
            let panel = shown.childWindows?.first { $0 is OfferPanel }
            NSLog(
                "snapshot: sign-in key %d offers %d busy %d",
                shown.isKeyWindow ? 1 : 0,
                panel == nil ? 0 : 1,
                context.standing.busy ? 1 : 0
            )
            await report("before", page)
            guard let panel else { return }
            panel.contentView
                .map { captureView($0, to: URL(fileURLWithPath: prefix + "-offer.png")) }
            captureWindow(shown, to: URL(fileURLWithPath: prefix + "-signin.png"))
            press(125, "\u{F701}", in: shown)
            press(36, "\r", in: shown)
            let patience = environment["SICKLE_SNAPSHOT_SIGNIN_WAIT"].flatMap(Double.init) ?? 3
            try? await Task.sleep(for: .seconds(patience))
            await report("after", page)
            NSLog("snapshot: sign-in busy %d then", context.standing.busy ? 1 : 0)
        }

        private static func click(_ spot: NSPoint, in page: WKWebView, of window: NSWindow) {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                NSEvent.mouseEvent(
                    with: type, location: page.convert(spot, to: nil), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1,
                    pressure: 1
                ).map { type == .leftMouseDown ? page.mouseDown(with: $0) : page.mouseUp(with: $0) }
            }
        }

        private static func press(_ code: UInt16, _ characters: String, in window: NSWindow) {
            NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: characters, charactersIgnoringModifiers: characters,
                isARepeat: false, keyCode: code
            ).map { NSApp.postEvent($0, atStart: false) }
        }

        private static func middle(of selector: String, in page: WKWebView) async -> NSPoint? {
            let found = try? await page.callAsyncJavaScript(
                """
                const box = document.querySelector(selector)?.getBoundingClientRect();
                return box ? [box.left + box.width / 2, box.top + box.height / 2] : null;
                """,
                arguments: ["selector": selector], in: nil, contentWorld: PageScripts.world
            ) as? [Double]
            guard let found, found.count == 2 else { return nil }
            let aside = (ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_SIGNIN_ASIDE"] ?? "")
                .split(separator: ",").compactMap { Double($0) }
            let x = found[0] + (aside.first ?? 0)
            let y = found[1] + (aside.last ?? 0)
            return NSPoint(x: x, y: page.isFlipped ? y : page.bounds.height - y)
        }

        private static func report(_ moment: String, _ page: WKWebView) async {
            let held = try? await page.evaluateJavaScript(
                "[...document.querySelectorAll('input')].map((f) => f.id + '=' + f.value).join()",
                in: nil, contentWorld: PageScripts.world
            )
            NSLog("snapshot: sign-in %@ %@", moment, String(describing: held))
        }
    }
#endif
