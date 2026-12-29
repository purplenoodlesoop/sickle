import AppKit
import FlutterMacOS
import ObjectiveC
import QuartzCore

/// Times every Flutter view's frames from a view that is on screen. With several views,
/// Flutter's macOS engine waits for the display of whichever view comes first in its
/// table, whether or not that view is showing (flutter/flutter#142845, left unfinished in
/// the engine): a hidden overlay or a minimised window would stall every other view.
/// This replaces that one method of the engine at launch so each frame waits on the
/// display link of a visible view, the key window's when it has one; with nothing on
/// screen it defers to the engine's own choice. It reaches private engine names, so it
/// checks them first and stops Sickle with a clear message if a Flutter update moved
/// them. Remove it once the engine picks the right view itself.
nonisolated enum FrameTiming {
    private typealias Request = @convention(c) (AnyObject, Selector, UInt) -> Void
    private typealias Lookup = @convention(c) (AnyObject, Selector, Int64) -> AnyObject?

    private static let request = NSSelectorFromString("onVSync:")
    private static let wait = NSSelectorFromString("waitForVSync:")
    private static let lookup = NSSelectorFromString("viewControllerForIdentifier:")
    private nonisolated(unsafe) static var original: Request?
    /// The longest a frame request waited for the main thread since it was last read.
    @MainActor private static var worstHop: TimeInterval = 0

    @MainActor static func takeWorstHop() -> TimeInterval {
        defer { worstHop = 0 }
        return worstHop
    }

    static func install() {
        guard original == nil else { return }
        guard let method = class_getInstanceMethod(FlutterEngine.self, request),
              let waiters = class_getInstanceVariable(FlutterEngine.self, "_vsyncWaiters"),
              FlutterEngine.instancesRespond(to: lookup),
              let waiterClass = NSClassFromString("FlutterVSyncWaiter"),
              waiterClass.instancesRespond(to: wait)
        else {
            fatalError("Flutter's engine no longer has the frame timing Sickle corrects.")
        }
        original = unsafeBitCast(method_getImplementation(method), to: Request.self)
        let replacement: @convention(block) (AnyObject, UInt) -> Void = { engine, baton in
            let asked = CACurrentMediaTime()
            let time = {
                let hop = CACurrentMediaTime() - asked
                MainActor.assumeIsolated {
                    worstHop = max(worstHop, hop)
                }
                let chosen = visibleWaiter(of: engine, in: waiters)
                FrameProbe.shared?.note(String(
                    format: "vsync hop=%.2fms waiter=%@", hop * 1000,
                    chosen
                        .map { String(UInt(bitPattern: ObjectIdentifier($0).hashValue), radix: 16) }
                        ?? "engine"
                ))
                if let waiter = chosen {
                    let call = unsafeBitCast(
                        class_getMethodImplementation(type(of: waiter), wait), to: Request.self
                    )
                    call(waiter, wait, baton)
                } else {
                    original?(engine, request, baton)
                }
            }
            if Thread.isMainThread {
                time()
            } else {
                DispatchQueue.main.async(execute: time)
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(replacement))
    }

    private static func visibleWaiter(of engine: AnyObject, in ivar: Ivar) -> AnyObject? {
        guard let table = object_getIvar(engine, ivar) as? NSMapTable<NSNumber, AnyObject>
        else { return nil }
        objc_sync_enter(table)
        defer { objc_sync_exit(table) }
        let keys = table.keyEnumerator().allObjects.compactMap { $0 as? NSNumber }
        let find = unsafeBitCast(
            class_getMethodImplementation(type(of: engine), lookup), to: Lookup.self
        )
        let windows = keys.compactMap { key -> (NSNumber, NSWindow)? in
            guard let controller = find(engine, lookup, key.int64Value) as? NSViewController,
                  let window = controller.viewIfLoaded?.window,
                  window.isVisible, !window.isMiniaturized
            else { return nil }
            return (key, window)
        }
        let chosen = windows.first { $0.1.isKeyWindow }
            ?? windows.first { $0.1.occlusionState.contains(.visible) }
            ?? windows.first
        return chosen.flatMap { table.object(forKey: $0.0) }
    }
}
