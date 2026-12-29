import Foundation
import os

/// Logs, in the clear under the performance category, every change in the Mac's thermal
/// state, with Sickle's memory footprint, and in a Debug build every moment the main
/// thread answers late. When the page and the sidebar both scroll badly for a while, the
/// log then tells a busy main thread from a hot or memory-starved Mac.
final nonisolated class StallWatch: @unchecked Sendable {
    static let log = Logger(subsystem: "app.sickle", category: "performance")

    #if DEBUG
        /// How often the main thread is asked to answer, and how late counts as a stall.
        static let interval: TimeInterval = 0.5
        static let late: TimeInterval = 0.1

        private let queue = DispatchQueue(label: "app.sickle.stalls", qos: .utility)
    #endif

    private var thermal: NSObjectProtocol?

    func start() {
        thermal = NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: nil
        ) { _ in
            let state = Self.name(ProcessInfo.processInfo.thermalState)
            let memory = Self.footprint()
            Self.log.notice("thermal state \(state, privacy: .public), footprint \(memory) MB")
        }
        #if DEBUG
            probe()
        #endif
    }

    #if DEBUG
        private func probe() {
            queue.asyncAfter(deadline: .now() + Self.interval) { [self] in
                let asked = Date()
                DispatchQueue.main.async { [self] in
                    let waited = Date().timeIntervalSince(asked)
                    if waited >= Self.late {
                        let millis = Int(waited * 1000)
                        let state = Self.name(ProcessInfo.processInfo.thermalState)
                        let memory = Self.footprint()
                        Self.log.notice("""
                        main thread answered \(millis) ms late; \
                        thermal \(state, privacy: .public), footprint \(memory) MB
                        """)
                    }
                    probe()
                }
            }
        }
    #endif

    static func name(_ state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal: "nominal"
        case .fair: "fair"
        case .serious: "serious"
        case .critical: "critical"
        @unknown default: "unknown"
        }
    }

    /// Sickle's own memory footprint in megabytes, as Activity Monitor shows it.
    static func footprint() -> Int {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size
        )
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        return Int(info.phys_footprint / 1_048_576)
    }
}
