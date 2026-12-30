#if DEBUG
    import AppKit

    extension DevelopmentSnapshot {
        /// Takes the Space of a window away and restores windows hidden, and logs whether a
        /// window was ever left without a Space or without its sidebar. It closes the windows
        /// that there are. Run with SICKLE_SNAPSHOT_SHOW=windows and read the DRIVE lines.
        static func driveWindows(_ context: AppContext) async {
            let windows = context.windows
            func check(_ name: String, _ ok: Bool) {
                NSLog("DRIVE %@ %@", ok ? "ok" : "FAIL", name)
            }
            func wait() async { try? await Task.sleep(for: .seconds(1)) }
            func whole() -> Bool {
                windows.controllers.allSatisfy { $0.space?.archived == false }
                    && Set(windows.controllers.map(\.spaceID)).count == windows.controllers.count
            }
            NSLog("DRIVE windows at the start: %d", windows.controllers.count)
            check(
                "open Spaces are the ones shown",
                Set(context.store.state.session.openSpaces)
                    == Set(windows.controllers.map(\.spaceID))
            )
            let count = windows.controllers.count
            guard let window = windows.standard else { return check("a window", false) }
            for (name, end) in [
                ("archived", SpaceAction.archive), ("removed", SpaceAction.remove),
            ] {
                let made = Space(name: "Drive Space")
                await context.store.send(.space(.create(made)))
                windows.show(made.id, in: window)
                await wait()
                check("\(name): shown", window.spaceID == made.id)
                context.store.dispatch(.space(end(made.id)))
                await wait()
                check("\(name): the window has a Space", !windows.controllers.isEmpty && whole())
                check("\(name): as many windows", windows.controllers.count == count)
                context.store.dispatch(.space(.remove(made.id)))
            }
            windows.controllers.forEach { $0.window?.close() }
            await wait()
            windows.restore(showing: false)
            check("restored hidden", windows.standard?.window?.isVisible == false)
            windows.comeForward()
            await wait()
            check("come forward: visible", windows.standard?.window?.isVisible == true)
            check("come forward: sidebar", windows.standard?.sidebarController != nil)
            NSLog("DRIVE done")
        }
    }
#endif
