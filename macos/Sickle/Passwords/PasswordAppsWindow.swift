import AppKit
import ExtensionKit

/// The system's own list of the applications that may offer passwords to Sickle, with a switch to
/// each. Only the owner of the Mac can turn one on.
enum PasswordAppsWindow {
    private static var shown: NSWindow?

    static var isOpen: Bool { shown?.isVisible == true }

    static func show() {
        let window = shown ?? made()
        shown = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private static func made() -> NSWindow {
        let window = NSWindow(contentViewController: EXAppExtensionBrowserViewController())
        window.title = "Password Apps"
        window.styleMask = [.titled, .closable, .resizable]
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 480, height: 360))
        window.center()
        return window
    }
}
