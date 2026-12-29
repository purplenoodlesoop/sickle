import AppKit

/// Sickle updates in place: `nix run .#install` builds the Release app and copies it over
/// the running one. Sickle notices its executable changed on disk, offers a restart, and
/// relaunches into the new build; the new instance waits for the old one to finish
/// saving before it reads the profile.
@MainActor
final class SelfUpdate {
    static let menuTag = 7001
    private nonisolated static let afterArgument = "--sickle-after"
    private let launched = SelfUpdate.identity()
    private var seen: NSObject?
    private var offered: NSObject?
    private var watching: (any DispatchSourceFileSystemObject)?
    var offer: () -> Void = {}

    var available: Bool { offered != nil }

    private static func identity() -> NSObject? {
        guard let executable = Bundle.main.executableURL else { return nil }
        let values = try? executable.resourceValues(forKeys: [.fileResourceIdentifierKey])
        return values?.fileResourceIdentifier as? NSObject
    }

    /// Hears when the file that this runs from is taken out of its place. The one that
    /// came instead is watched next.
    func watch() {
        watching?.cancel()
        watching = nil
        guard let executable = Bundle.main.executableURL else { return }
        let file = open(executable.path, O_EVTONLY)
        guard file >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: file, eventMask: [.delete, .rename, .link, .write], queue: .main
        )
        source.setEventHandler { [weak self] in
            // By then the other one is in its place, which may take a moment.
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { self?.check() }
        }
        source.setCancelHandler { close(file) }
        source.resume()
        watching = source
    }

    /// A changed executable counts once it has stayed the same across two checks, so a
    /// copy still in progress is never offered.
    func check() {
        guard let current = Self.identity(), let launched, !current.isEqual(launched) else {
            return
        }
        guard let seen, seen.isEqual(current) else {
            seen = current
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in self?.check() }
            return
        }
        guard !(offered?.isEqual(current) ?? false) else { return }
        offered = current
        watch()
        NSLog("update: a new build is installed")
        for menu in NSApp.mainMenu?.items.compactMap(\.submenu) ?? [] {
            menu.item(withTag: Self.menuTag)?.isHidden = false
        }
        offer()
        #if DEBUG
            if ProcessInfo.processInfo.environment["SICKLE_SNAPSHOT_RESTART"] != nil { restart() }
        #endif
    }

    func restart() {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        configuration.arguments = [Self.afterArgument, String(getpid())]
        NSWorkspace.shared.openApplication(
            at: Bundle.main.bundleURL, configuration: configuration
        ) { _, error in
            if let error { NSLog("update: relaunch failed: %@", error.localizedDescription) }
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }

    /// Called first thing at launch: a relaunched Sickle waits for the instance it
    /// replaces to quit, and gives up if that one stays.
    nonisolated static func waitForPredecessor() {
        let arguments = CommandLine.arguments
        guard let index = arguments.firstIndex(of: afterArgument), index + 1 < arguments.count,
              let pid = pid_t(arguments[index + 1]) else { return }
        for _ in 0 ..< 300 {
            if kill(pid, 0) != 0 { return }
            usleep(50000)
        }
        exit(0)
    }
}

extension AppContext {
    func wireSelfUpdate() {
        wireStanding()
        selfUpdate.watch()
        selfUpdate.offer = { [weak self] in
            self?.windows.current?.toasts.show(
                "A new Sickle is installed.", undo: { self?.selfUpdate.restart() },
                button: "Restart", life: 30
            )
        }
    }
}
