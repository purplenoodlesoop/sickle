import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var context: AppContext?
    private var shortcuts: Shortcuts?
    private var clock: Timer?
    private var hotKey: GlobalHotKey?

    func applicationWillFinishLaunching(_: Notification) {
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleGetURL(_:with:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    /// A switch left open when Sickle lost focus never sees Control released; it is
    /// dropped, so the next Control-Tab opens the switcher afresh.
    func applicationDidResignActive(_: Notification) {
        guard let overlay = context?.overlay, overlay.switching else { return }
        overlay.dismiss()
    }

    func applicationDidBecomeActive(_: Notification) {
        Trace.mark("app active")
        context?.selfUpdate.check()
    }

    func applicationDidFinishLaunching(_: Notification) {
        let context = AppContext(profile: .standard())
        self.context = context
        NSApp.mainMenu = MainMenu.build(overrides: context.store.state.shortcuts)
        shortcuts = Shortcuts(store: context.store, handlers: Shortcuts.Handlers(
            switcher: { [weak self] step in self?.switcherStep(step) },
            switching: { [weak self] in self?.context?.overlay.switching ?? false },
            switcherClose: { [weak self] in self?.context?.overlay.switcherClose() },
            controlReleased: { [weak self] in self?.context?.overlay.switcherCommit() },
            escape: { [weak self] in self?.escape() ?? false },
            extensionCommand: { [weak self] event in
                self?.context?.extensions.perform(event) ?? false
            }
        ))
        context.shortcuts = shortcuts
        hotKey = GlobalHotKey { [weak self] in self?.openLittleFromAnywhere() }
        _ = context.store.observe { [weak self] state, previous in
            guard state.shortcuts != previous.shortcuts else { return }
            self?.registerHotKey()
            if let menu = NSApp.mainMenu {
                CommandMenu.refresh(menu, overrides: state.shortcuts)
            }
        }
        registerHotKey()
        installMonitors()
        context.store.whenReady { context.windows.restore() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { context.overlay.start() }
        clock = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.context?.tick(at: Date()) }
        }
        #if DEBUG
            DevelopmentSnapshot.openRequested(context: context)
            DevelopmentSnapshot.scheduleIfRequested(context: context)
            DevelopmentSnapshot.watchActivation(context: context)
        #endif
        NSApp.activate()
    }

    private func installMonitors() {
        NotificationCenter.default.addObserver(
            forName: .sickleOpenLink, object: nil, queue: .main
        ) { [weak self] note in
            let url = note.object as? URL
            let tab = note.userInfo?["tab"] as? TabID
            let background = note.userInfo?["background"] as? Bool ?? false
            MainActor.assumeIsolated {
                guard let url, let context = self?.context else { return }
                let space = tab.flatMap { context.store.state.space(containing: $0)?.id }
                    ?? context.windows.standard?.spaceID
                guard let space else { return }
                context.openFromPage(url, in: space, select: !background)
            }
        }
        NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            if let window = self?.context?.windows.controllers
                .first(where: { $0.window === event.window })
            {
                window.paneClicked(at: event.locationInWindow)
            }
            return event
        }
    }

    private func perform(_ command: Command) {
        guard let context else { return }
        if let little = context.windows.keyLittle, little.perform(command) { return }
        if command == .openLittle {
            openLittle()
            return
        }
        guard let window = context.windows.current else { return }
        CommandRunner(window: window).perform(command)
    }

    private func registerHotKey() {
        guard let context else { return }
        hotKey?.register(Command.shortcut(
            for: .openLittle,
            overrides: context.store.state.shortcuts
        ))
    }

    private func openLittleFromAnywhere() {
        guard let context, !NSApp.isActive || context.windows.keyLittle == nil else { return }
        openLittle()
    }

    private func openLittle() {
        guard let context else { return }
        let windows = context.windows.controllers.count
        Trace
            .beginUnlessRecent(
                "standalone bar requested  active=\(NSApp.isActive) windows=\(windows)"
            )
        if context.windows.standard == nil {
            context.windows.restore(showing: false)
            Trace.mark("window restored hidden")
        }
        guard let main = context.windows.standard else { return }
        context.overlay.openCommandBar(standaloneWith: main.host, space: main.spaceID)
    }

    /// Control-Tab acts on the browser window in front, bringing it forward when
    /// another of Sickle's windows had the keyboard.
    private func switcherStep(_ step: Int) {
        guard let context, NSApp.isActive, let window = context.windows.frontmost else { return }
        if let shown = window.window, !shown.isKeyWindow, !(NSApp.keyWindow is OverlayPanel) {
            shown.makeKeyAndOrderFront(nil)
        }
        context.overlay.switcherStep(in: window, by: step)
    }

    private func escape() -> Bool {
        guard let context else { return false }
        if context.overlay.switching {
            context.overlay.dismiss()
            return true
        }
        guard let window = context.windows.current, window.window?.isKeyWindow ?? false else {
            return false
        }
        if window.hideFind() {
            return true
        }
        if window.panelOpen {
            window.closePanel()
            return true
        }
        return false
    }

    @objc func restartToUpdate(_: Any?) {
        context?.selfUpdate.restart()
    }

    @objc func showPasswordApps(_: Any?) {
        PasswordAppsWindow.show()
    }

    @objc func newPrivateWindow(_: Any?) {
        context?.windows.openPrivate(url: nil)
    }

    @objc func runCommand(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let command = Command(rawValue: raw) else { return }
        perform(command)
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows: Bool) -> Bool {
        if !hasVisibleWindows { context?.windows.restore() }
        return true
    }

    /// The Dart core writes the profile, so quitting waits for it to write what is
    /// pending, a second at most.
    func applicationShouldTerminate(_: NSApplication) -> NSApplication.TerminateReply {
        guard let context else { return .terminateNow }
        context.keepPages()
        let store = context.store
        let quitting = Quitting()
        store.flush { quitting.reply() }
        let fallback = Timer(timeInterval: 1, repeats: false) { _ in
            MainActor.assumeIsolated { quitting.reply() }
        }
        RunLoop.main.add(fallback, forMode: .modalPanel)
        RunLoop.main.add(fallback, forMode: .common)
        return .terminateLater
    }

    @objc private func handleGetURL(
        _ event: NSAppleEventDescriptor,
        with _: NSAppleEventDescriptor
    ) {
        guard let text = event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))?.stringValue,
              let url = URL(string: text)
        else { return }
        context?.openExternal(url, sourceApp: Self.sourceApp)
    }

    func application(_: NSApplication, open urls: [URL]) {
        for url in urls {
            context?.openExternal(url, sourceApp: Self.sourceApp)
        }
    }

    private static var sourceApp: String? {
        let front = NSWorkspace.shared.frontmostApplication
        guard front?.bundleIdentifier != Bundle.main.bundleIdentifier else { return nil }
        return front?.bundleIdentifier
    }
}

/// Answers macOS once, whichever comes first: the core having written the profile, or
/// the second Sickle allows it. Both arrive in AppKit's modal run loop mode, where work
/// queued for the main actor would wait until after the quit.
@MainActor
private final class Quitting {
    private var answered = false

    func reply() {
        guard !answered else { return }
        answered = true
        NSApp.reply(toApplicationShouldTerminate: true)
    }
}
