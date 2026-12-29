import AppKit

/// Tells the core when it changes whether an update may cut Sickle off now. Every cause
/// says so itself: the windows, the pages, the downloads and the screen.
@MainActor
final class StandingReporter {
    private let store: AppStore
    private let now: () -> WindowStanding?
    private var sent: WindowStanding?
    private var scheduled = false

    init(store: AppStore, now: @escaping () -> WindowStanding?) {
        self.store = store
        self.now = now
        let windows: [Notification.Name] = [
            NSWindow.didBecomeKeyNotification, NSWindow.willCloseNotification,
            NSWindow.didMiniaturizeNotification, NSWindow.didDeminiaturizeNotification,
            NSWindow.didEnterFullScreenNotification, NSWindow.didExitFullScreenNotification,
            NSWindow.willBeginSheetNotification, NSWindow.didEndSheetNotification,
        ]
        for name in windows {
            NotificationCenter.default.addObserver(
                forName: name, object: nil, queue: .main
            ) { [weak self] _ in MainActor.assumeIsolated { self?.changed() } }
        }
    }

    /// Several causes in one turn of the main loop are one change.
    func changed() {
        guard !scheduled else { return }
        scheduled = true
        Task { [weak self] in self?.report() }
    }

    private func report() {
        scheduled = false
        guard let standing = now(), standing != sent else { return }
        sent = standing
        store.report(standing: standing)
    }
}

/// Whether anybody can see this session: not while the screens are asleep, and not while
/// the Mac is another user's. A locked screen that is lit is seen by whoever unlocks it.
@MainActor
final class Screen {
    private(set) var asleep: Bool
    private(set) var ours: Bool
    var changed: () -> Void = {}

    var watched: Bool { ours && !asleep }

    init(
        asleep: Bool = CGDisplayIsAsleep(CGMainDisplayID()) != 0,
        ours: Bool = Screen.isOurs
    ) {
        self.asleep = asleep
        self.ours = ours
        on(NSWorkspace.screensDidSleepNotification) { $0.asleep = true }
        on(NSWorkspace.screensDidWakeNotification) { $0.asleep = false }
        on(NSWorkspace.sessionDidResignActiveNotification) { $0.ours = false }
        on(NSWorkspace.sessionDidBecomeActiveNotification) { $0.ours = true }
    }

    private static var isOurs: Bool {
        let session = CGSessionCopyCurrentDictionary() as? [String: Any]
        return session?[kCGSessionOnConsoleKey] as? Bool ?? true
    }

    private func on(_ name: Notification.Name, _ act: @escaping @MainActor (Screen) -> Void) {
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: name, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                act(self)
                self.changed()
            }
        }
    }
}
