import AppKit
import os
import WebKit

/// What the core hears of memory: how short macOS says it is, which pages take more than is
/// sensible, which far more, and whether nobody has been at the Mac for long.
nonisolated struct Strain: Equatable {
    enum Shortage: String {
        case none, warned, critical
    }

    var shortage = Shortage.none
    var heavy: Set<TabID> = []
    var huge: Set<TabID> = []
    var away = false
}

/// Hears from WebKit when a page has grown past a step, and from macOS when memory runs short.
/// WebKit itself stops a page only at eight gigabytes or more, and macOS counts all of it as
/// Sickle's.
final class MemoryWatch: NSObject {
    private static let log = Logger(subsystem: "app.sickle", category: "performance")
    private static let gigabyte = 1 << 30
    static let awayAfter: TimeInterval = 1800

    /// A sixteenth of the Mac's memory is too much for a page that nobody looks at, and an eighth
    /// far too much for any.
    static let heavy = max(gigabyte, Int(ProcessInfo.processInfo.physicalMemory) / 16)
    static let huge = heavy * 2

    private(set) var shortage = Strain.Shortage.none
    private(set) var hasGrown = false
    var changed: () -> Void = {}
    private var source: (any DispatchSourceMemoryPressure)?

    func start() {
        let source = DispatchSource.makeMemoryPressureSource(
            eventMask: [.normal, .warning, .critical], queue: .main
        )
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                guard let self, let event = self.source?.data else { return }
                self.heard(event)
            }
        }
        source.activate()
        self.source = source
    }

    func heard(_ event: DispatchSource.MemoryPressureEvent) {
        shortage = event.contains(.critical) ? .critical
            : event.contains(.warning) ? .warned : .none
        let word = shortage.rawValue
        Self.log.notice("memory is \(word, privacy: .public)")
        changed()
    }

    /// Weighs the pages only once WebKit has said that one has grown, and until all are small
    /// again: it says so once for each step of a process.
    func strain(of pages: [TabID: TabHost], at now: Date) -> Strain {
        var strain = Strain(shortage: shortage, away: Self.isAway)
        guard hasGrown else { return strain }
        let sizes = PageProcesses.footprints(of: pages.mapValues(\.webView))
        hasGrown = sizes.values.contains { $0 >= Self.heavy / 2 }
        for (id, size) in sizes where size >= Self.heavy {
            strain.heavy.insert(id)
            // One that is this large soon after its start needs that much, so it is left alone.
            if size >= Self.huge, let page = pages[id],
               now.timeIntervalSince(page.bornAt) >= Self.awayAfter
            {
                strain.huge.insert(id)
            }
        }
        return strain
    }

    // swiftlint:disable line_length function_parameter_count
    @objc(
        websiteDataStore:domain:didExceedMemoryFootprintThreshold:withPageCount:processLifetime:inForeground:wasPrivateRelayed:canSuspend:
    )
    func websiteDataStore(
        _: WKWebsiteDataStore, domain _: String, didExceed footprint: UInt, pages _: UInt,
        lifetime _: TimeInterval, inForeground _: Bool, wasRelayed _: Bool, canSuspend _: Bool
    ) {
        Self.log.notice("a page has grown past \(footprint >> 20) MB")
        hasGrown = true
        changed()
    }

    // swiftlint:enable line_length function_parameter_count

    /// Since the last key, click or move anywhere on the Mac.
    static var isAway: Bool {
        guard let anything = CGEventType(rawValue: ~0) else { return false }
        return CGEventSource.secondsSinceLastEventType(
            .combinedSessionState, eventType: anything
        ) > awayAfter
    }
}

/// WebKit's processes of pages, through the parts of it that Safari uses.
enum PageProcesses {
    /// The pool of all pages, whose processes say when they have grown past each of the steps.
    static func pool(
        steps: [Int] = (1 ... 8).map { MemoryWatch.heavy * $0 }, every seconds: TimeInterval? = nil
    ) -> WKProcessPool {
        let thresholds = "memoryFootprintNotificationThresholds"
        let make = NSSelectorFromString("_processPoolWithConfiguration:")
        guard let type = NSClassFromString("_WKProcessPoolConfiguration") as? NSObject.Type,
              type.instancesRespond(to: NSSelectorFromString(thresholds)),
              WKProcessPool.responds(to: make) else { return WKProcessPool() }
        let configuration = type.init()
        configuration.setValue(steps.map { NSNumber(value: $0) }, forKey: thresholds)
        if let seconds {
            configuration.setValue(seconds, forKey: "memoryFootprintPollIntervalForTesting")
        }
        let pool = (WKProcessPool.self as AnyObject).perform(make, with: configuration)?
            .takeUnretainedValue() as? WKProcessPool
        return pool ?? WKProcessPool()
    }

    static func report(_ store: WKWebsiteDataStore, to watch: MemoryWatch) {
        guard store.responds(to: NSSelectorFromString("set_delegate:")) else { return }
        store.setValue(watch, forKey: "_delegate")
    }

    /// Bytes per page. Pages that share a process share its weight, since it ends with the last.
    static func footprints(of pages: [TabID: WKWebView]) -> [TabID: Int] {
        let all = NSSelectorFromString("_webContentProcessInfo")
        guard WKProcessPool.responds(to: all),
              let processes = (WKProcessPool.self as AnyObject).perform(all)?
              .takeUnretainedValue() as? [NSObject] else { return [:] }
        var sizes: [ObjectIdentifier: Int] = [:]
        for process in processes {
            guard let size = process.value(forKey: "physicalFootprint") as? Int,
                  let views = process.value(forKey: "webViews") as? [WKWebView] else { continue }
            for view in views {
                sizes[ObjectIdentifier(view)] = size
            }
        }
        return pages.compactMapValues { sizes[ObjectIdentifier($0)] }
    }
}
