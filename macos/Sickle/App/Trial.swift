#if DEBUG
    import AppKit

    /// A Debug Sickle is a trial copy, beside the one its owner works in: it has an identifier
    /// and so a profile of its own, no Dock icon, takes no keyboard, and its windows lie far
    /// outside every screen, where they are drawn all the same.
    enum Trial {
        static let isOn = Bundle.main.bundleIdentifier != "app.sickle"
        static let far = NSPoint(x: -30000, y: -30000)

        static func hush() {
            guard isOn else { return }
            replaceProfile()
            if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil {
                // A crash ends it without the dialog of macOS.
                for number in [SIGTRAP, SIGSEGV, SIGABRT, SIGILL, SIGBUS] {
                    signal(number) { _exit(100 + $0) }
                }
            }
            let window: [(Selector, Selector)] = [
                (#selector(NSWindow.setFrame(_:display:)), #selector(NSWindow.trialSetFrame)),
                (#selector(NSWindow.setFrameOrigin(_:)), #selector(NSWindow.trialSetOrigin)),
                (
                    #selector(NSWindow.constrainFrameRect(_:to:)),
                    #selector(NSWindow.trialConstrain)
                ),
                (#selector(NSWindow.makeKeyAndOrderFront(_:)), #selector(NSWindow.trialShow)),
                (#selector(NSWindow.orderFront(_:)), #selector(NSWindow.trialOrderFront)),
                (#selector(NSWindow.orderFrontRegardless), #selector(NSWindow.trialOrderAnyway)),
                (#selector(NSWindow.makeKey), #selector(NSWindow.trialMakeKey)),
            ]
            for (theirs, ours) in window {
                swap(NSWindow.self, theirs, ours)
            }
            swap(
                NSApplication.self, NSSelectorFromString("activate"),
                #selector(NSApplication.trialActivate)
            )
            swap(
                NSApplication.self, #selector(NSApplication.activate(ignoringOtherApps:)),
                #selector(NSApplication.trialActivateIgnoring)
            )
        }

        /// SICKLE_TRIAL_PROFILE holds the files that the copy begins with, by their names, such
        /// as {"spaces": [{"id": "a", "name": "A"}], "session": {"openSpaces": ["a"]}}.
        private static func replaceProfile() {
            guard let text = ProcessInfo.processInfo.environment["SICKLE_TRIAL_PROFILE"],
                  let files = try? JSONSerialization
                  .jsonObject(with: Data(text.utf8)) as? [String: Any]
            else { return }
            let folder = Profile.standard().directory
            try? FileManager.default.removeItem(at: folder)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for (name, content) in files {
                try? JSONSerialization.data(withJSONObject: content)
                    .write(to: folder.appending(path: "\(name).json"))
            }
        }

        private static func swap(_ type: AnyClass, _ theirs: Selector, _ ours: Selector) {
            guard let old = class_getInstanceMethod(type, theirs),
                  let new = class_getInstanceMethod(type, ours)
            else { fatalError("macOS has no \(theirs)") }
            method_exchangeImplementations(old, new)
        }
    }

    /// Once exchanged, each of these names calls what macOS does.
    private extension NSWindow {
        @objc func trialSetFrame(_ frame: NSRect, display: Bool) {
            trialSetFrame(NSRect(origin: Trial.far, size: frame.size), display: display)
        }

        @objc func trialSetOrigin(_: NSPoint) { trialSetOrigin(Trial.far) }
        @objc func trialConstrain(_ frame: NSRect, to _: NSScreen?) -> NSRect { frame }
        @objc func trialShow(_ sender: Any?) { appear(sender) }
        @objc func trialOrderFront(_ sender: Any?) { appear(sender) }
        @objc func trialOrderAnyway() { appear(nil) }
        @objc func trialMakeKey() {}

        func appear(_ sender: Any?) {
            setFrameOrigin(Trial.far)
            orderBack(sender)
        }
    }

    private extension NSApplication {
        @objc func trialActivate() {}
        @objc func trialActivateIgnoring(_: Bool) {}
    }
#endif
