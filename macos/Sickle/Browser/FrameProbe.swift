import AppKit
import ObjectiveC
import QuartzCore

/// Opt-in tracing of how the sidebar's frames reach the screen, for taking a choppy
/// scroll apart frame by frame. Off unless Sickle starts with SICKLE_PROBE=1; then it
/// writes swift.txt in a "Sickle probe" folder in Downloads, one line per event,
/// each led by the time it happened in seconds of CACurrentMediaTime:
/// - `scroll`: a scroll event as the app dispatches it, with the time the system made it;
/// - `link`: a display-link tick reaching a Flutter view's frame waiter;
/// - `vsync`: the engine asking for a frame, and how long it waited for the main thread;
/// - `present`: a rendered frame handed over for the screen, and when it is due;
/// - `commit`: that frame put into the view's layer on the main thread;
/// - `busy`: a turn of the main thread's run loop that took two milliseconds or more;
/// - `shown`: the screen putting a new picture up, at the time the system gives for it.
/// Nothing in it records what a page shows or where it is.
final nonisolated class FrameProbe: @unchecked Sendable {
    static let shared: FrameProbe? =
        ProcessInfo.processInfo.environment["SICKLE_PROBE"] == "1" ? FrameProbe() : nil

    private typealias Tick = @convention(c) (AnyObject, Selector, Double, Double) -> Void
    private typealias Present = @convention(c) (
        AnyObject, Selector, NSArray, Double, (@convention(block) () -> Void)?
    ) -> Void

    private let lock = NSLock()
    private var lines: [String] = []
    private let queue = DispatchQueue(label: "app.sickle.probe", qos: .utility)
    private let handle: FileHandle?
    private var monitor: Any?
    private var awake: CFTimeInterval = 0
    private var watched: NSObject?

    private init() {
        // The real Downloads, which Sickle may write; the sandbox's own copy is hidden.
        let home = getpwuid(getuid()).map { String(cString: $0.pointee.pw_dir) }
            ?? NSHomeDirectory()
        let folder = URL(fileURLWithPath: home)
            .appendingPathComponent("Downloads/Sickle probe")
        setenv("SICKLE_PROBE_FOLDER", folder.path, 1)
        let url = folder.appendingPathComponent("swift.txt")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            FileManager.default.createFile(atPath: url.path, contents: nil)
            handle = try FileHandle(forWritingTo: url)
            StallWatch.log.notice("frame probe writing to \(url.path, privacy: .public)")
        } catch {
            handle = nil
            StallWatch.log.error("frame probe cannot write \(url.path, privacy: .public): \(error)")
        }
    }

    func note(_ line: String) {
        let stamped = String(format: "%.6f ", CACurrentMediaTime()) + line
        lock.lock()
        lines.append(stamped)
        lock.unlock()
    }

    @MainActor func install() {
        hookTicks()
        hookPresents()
        watchScrolls()
        watchRunLoop()
        watchScreen()
        flush()
        note("probe started")
    }

    private func flush() {
        queue.asyncAfter(deadline: .now() + 0.5) { [self] in
            lock.lock()
            let taken = lines
            lines.removeAll(keepingCapacity: true)
            lock.unlock()
            if !taken.isEmpty {
                handle?.write(Data((taken.joined(separator: "\n") + "\n").utf8))
            }
            flush()
        }
    }

    private static func id(_ object: AnyObject) -> String {
        String(UInt(bitPattern: ObjectIdentifier(object).hashValue), radix: 16)
    }

    private func hookTicks() {
        let selector = NSSelectorFromString("onDisplayLink:targetTimestamp:")
        guard let waiter = NSClassFromString("FlutterVSyncWaiter"),
              let method = class_getInstanceMethod(waiter, selector)
        else { return note("no FlutterVSyncWaiter tick to hook") }
        let original = unsafeBitCast(method_getImplementation(method), to: Tick.self)
        typealias Block = @convention(block) (AnyObject, Double, Double) -> Void
        let replacement: Block = { [self] object, timestamp, target in
            note(String(
                format: "link waiter=%@ ts=%.6f target=%.6f", Self.id(object), timestamp, target
            ))
            original(object, selector, timestamp, target)
        }
        method_setImplementation(method, imp_implementationWithBlock(replacement))
    }

    private func hookPresents() {
        let selector = NSSelectorFromString("presentSurfaces:atTime:notify:")
        guard let manager = NSClassFromString("FlutterSurfaceManager"),
              let method = class_getInstanceMethod(manager, selector)
        else { return note("no FlutterSurfaceManager present to hook") }
        let original = unsafeBitCast(method_getImplementation(method), to: Present.self)
        let replacement: @convention(block) (
            AnyObject, NSArray, Double, (@convention(block) () -> Void)?
        ) -> Void = { [self] object, surfaces, time, notify in
            let view = Self.id(object)
            autoreleasepool { note(String(format: "present view=%@ due=%.6f", view, time)) }
            original(object, selector, surfaces, time) { [self] in
                note("commit view=\(view)")
                notify?()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(replacement))
    }

    @MainActor private func watchScrolls() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [self] event in
            note(String(
                format: "scroll made=%.6f phase=%lu momentum=%lu dy=%.2f window=%ld",
                event.timestamp, event.phase.rawValue, event.momentumPhase.rawValue,
                event.scrollingDeltaY, event.windowNumber
            ))
            return event
        }
    }

    /// Reads, every half millisecond on a thread of its own, when the screen last put up a
    /// new picture: the screen's real cadence, which can differ from the display link's.
    @MainActor private func watchScreen() {
        guard let screen = NSScreen.main else { return note("no screen to watch") }
        note(String(
            format: "screen fps=%ld min=%.4f max=%.4f granularity=%.4f",
            screen.maximumFramesPerSecond, screen.minimumRefreshInterval,
            screen.maximumRefreshInterval, screen.displayUpdateGranularity
        ))
        watched = screen
        // A method, not a closure: a closure written here would be checked for the main
        // thread when the probe's own thread runs it.
        let thread = Thread(block: poll)
        thread.qualityOfService = .userInteractive
        thread.start()
    }

    /// Reads the screen through key-value coding: AppKit marks NSScreen for the main
    /// thread, but this one property is a plain read of the system's display state.
    private nonisolated func poll() {
        guard let screen = watched else { return }
        var last: TimeInterval = 0
        while true {
            // This thread has no run loop to empty an autorelease pool, so each reading
            // gets its own; without it every reading would stay in memory.
            autoreleasepool {
                let shown = (screen.value(forKey: "lastDisplayUpdateTimestamp") as? Double) ?? 0
                if shown != last {
                    last = shown
                    note(String(format: "shown at=%.6f", shown))
                }
            }
            usleep(500)
        }
    }

    @MainActor private func watchRunLoop() {
        let activities = CFRunLoopActivity.afterWaiting.rawValue
            | CFRunLoopActivity.beforeWaiting.rawValue
        let observer = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault, activities, true, 0
        ) { [self] _, activity in
            let now = CACurrentMediaTime()
            if activity == .afterWaiting {
                awake = now
            } else if awake > 0, now - awake >= 0.002 {
                note(String(format: "busy from=%.6f ms=%.2f", awake, (now - awake) * 1000))
            }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
    }
}
