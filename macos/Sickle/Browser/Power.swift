import Foundation
import IOKit.ps

@MainActor
final class Power {
    var changed: () -> Void = {}

    init() {
        let callback: IOPowerSourceCallbackType = { context in
            guard let context else { return }
            let power = Unmanaged<Power>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { power.changed() }
        }
        let pointer = Unmanaged.passUnretained(self).toOpaque()
        if let made = IOPSNotificationCreateRunLoopSource(callback, pointer)?.takeRetainedValue() {
            CFRunLoopAddSource(CFRunLoopGetMain(), made, .defaultMode)
        }
        NotificationCenter.default.addObserver(
            forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main
        ) { [weak self] _ in MainActor.assumeIsolated { self?.changed() } }
    }

    nonisolated static var onBattery: Bool {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let type = IOPSGetProvidingPowerSourceType(info)?.takeUnretainedValue()
        else { return false }
        return (type as String) == (kIOPSBatteryPowerValue as String)
    }

    nonisolated static var constrained: Bool {
        ProcessInfo.processInfo.isLowPowerModeEnabled || onBattery
    }
}
