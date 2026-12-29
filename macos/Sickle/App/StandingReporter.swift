import AppKit

/// Tells the core when it changes whether an update may cut Sickle off now. Every cause
/// says so itself: the windows, the pages and the downloads.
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
