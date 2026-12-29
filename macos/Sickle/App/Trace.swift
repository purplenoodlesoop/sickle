import Foundation

nonisolated enum Trace {
    static let limit = 2_000_000
    static let window: TimeInterval = 20
    static let fresh: TimeInterval = 1
    private static let lock = NSLock()
    private nonisolated(unsafe) static var began = Date.distantPast
    private nonisolated(unsafe) static var last = Date.distantPast

    static let file: URL = Profile.standard().directory.appending(path: "trace.log")

    static func begin(_ label: String) {
        lock.withLock {
            let now = Date()
            began = now
            last = now
            write("\n\(now.formatted(.iso8601.time(includingFractionalSeconds: true)))  \(label)\n")
        }
    }

    static func beginUnlessRecent(_ label: String) {
        let recent = lock.withLock { Date().timeIntervalSince(began) < fresh }
        recent ? mark(label) : begin(label)
    }

    static func mark(_ label: String) {
        lock.withLock {
            let now = Date()
            guard now.timeIntervalSince(began) < window else { return }
            let line = String(
                format: "  %8.1f ms  +%7.1f  %@\n",
                now.timeIntervalSince(began) * 1000,
                now.timeIntervalSince(last) * 1000,
                label
            )
            last = now
            write(line)
        }
    }

    private static func write(_ text: String) {
        let url = file
        let manager = FileManager.default
        if let size = try? manager.attributesOfItem(atPath: url.path)[.size] as? Int, size > limit {
            try? manager.removeItem(at: url)
        }
        if let handle = try? FileHandle(forWritingTo: url) {
            try? handle.seekToEnd()
            try? handle.write(contentsOf: Data(text.utf8))
            try? handle.close()
        } else {
            try? manager.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try? Data(text.utf8).write(to: url)
        }
    }
}
