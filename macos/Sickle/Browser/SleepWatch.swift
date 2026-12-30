import AppKit
import os

/// No tab starts playing on its own after the Mac sleeps or locks. On waking, WebKit
/// resumes what its sleep interruption paused, macOS sends the Now Playing app a play
/// command when headphones reconnect, and a page may call play itself; a video left
/// paused or playing then started seconds after the lid opened, and a background
/// YouTube tab loaded and started its next video almost half a minute later. So once
/// the Mac has gone away, after it comes back any tab that reports playing is paused at
/// once, until the user first clicks or types in Sickle or five minutes pass.
final class SleepWatch {
    /// How long after waking or unlocking a tab playing by itself is paused.
    static let settle: TimeInterval = 300

    static let log = Logger(subsystem: "app.sickle", category: "media")

    private(set) var guardUntil = Date.distantPast
    private var monitor: Any?

    var guarding: Bool { Date() < guardUntil }

    /// True when a tab reporting it plays should be paused, the user not having
    /// done anything in Sickle since the Mac came back.
    func noted(_ id: TabID, playing now: Bool, at time: Date = Date()) -> Bool {
        guard now, time < guardUntil else { return false }
        let tab = String(id.rawValue.prefix(6))
        Self.log.notice("paused tab \(tab, privacy: .public) playing by itself after sleep")
        return true
    }

    /// The Mac is going to sleep or locking.
    func away() {
        Self.log.notice("the Mac is going away")
        guardUntil = .distantFuture
    }

    /// The Mac woke, its screen came on or it was unlocked.
    func back(at now: Date = Date()) {
        guard guardUntil > now else { return }
        Self.log.notice("the Mac is back")
        guardUntil = now.addingTimeInterval(Self.settle)
    }

    /// The user clicked or typed in Sickle: whatever plays now is theirs.
    func touched() {
        if guardUntil > Date() { Self.log.notice("the user acted; tabs may play") }
        guardUntil = .distantPast
    }

    func watch() {
        let workspace = NSWorkspace.shared.notificationCenter
        let distributed = DistributedNotificationCenter.default()
        on(workspace, NSWorkspace.willSleepNotification) { $0.away() }
        on(distributed, Notification.Name("com.apple.screenIsLocked")) { $0.away() }
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            on(workspace, name) { $0.back() }
        }
        on(distributed, Notification.Name("com.apple.screenIsUnlocked")) { $0.back() }
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .keyDown]
        ) { [weak self] event in
            self?.touched()
            return event
        }
    }
}

private extension SleepWatch {
    func on(
        _ center: NotificationCenter,
        _ name: Notification.Name,
        _ act: @escaping @MainActor (SleepWatch) -> Void
    ) {
        _ = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self.map(act) }
        }
    }
}

extension AppContext {
    func wireSleep() {
        sleep.watch()
        registry.memory.changed = { [weak self] in self?.tick(at: Date()) }
        PageProcesses.report(DataStores.shared, to: registry.memory)
        registry.memory.start()
    }

    /// Pauses a tab that WebKit resumed on waking, before the user has done anything.
    func holdAfterSleep(_ host: TabHost) {
        if sleep.noted(host.id, playing: host.media.playing) {
            host.control("pause")
        }
    }
}
