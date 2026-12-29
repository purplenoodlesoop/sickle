import AppKit
import WebKit

extension LittleWindowController: WKWebExtensionWindow {
    func tabs(for _: WKWebExtensionContext) -> [any WKWebExtensionTab] {
        [host]
    }

    func activeTab(for _: WKWebExtensionContext) -> (any WKWebExtensionTab)? {
        host
    }

    func windowType(for _: WKWebExtensionContext) -> WKWebExtension.WindowType {
        .popup
    }

    func windowState(for _: WKWebExtensionContext) -> WKWebExtension.WindowState {
        guard let window else { return .normal }
        if window.styleMask.contains(.fullScreen) { return .fullscreen }
        if window.isMiniaturized { return .minimized }
        return .normal
    }

    func setWindowState(
        _ state: WKWebExtension.WindowState,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        switch state {
        case .minimized: window?.miniaturize(nil)
        default: window?.deminiaturize(nil)
        }
        completionHandler(nil)
    }

    func isPrivate(for _: WKWebExtensionContext) -> Bool {
        false
    }

    func screenFrame(for _: WKWebExtensionContext) -> CGRect {
        window?.screen?.frame ?? .zero
    }

    func frame(for _: WKWebExtensionContext) -> CGRect {
        window?.frame ?? .zero
    }

    func setFrame(
        _ frame: CGRect,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        window?.setFrame(frame, display: true)
        completionHandler(nil)
    }

    func focus(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        completionHandler(nil)
    }

    func close(for _: WKWebExtensionContext, completionHandler: @escaping ((any Error)?) -> Void) {
        close()
        completionHandler(nil)
    }
}
