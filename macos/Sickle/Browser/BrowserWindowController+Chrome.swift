import AppKit
import WebKit

extension BrowserWindowController {
    func applyChrome(_ theme: SpaceTheme?) {
        guard let window else { return }
        let appearance: NSAppearance? = switch theme?.appearance ?? .dark {
        case .dark: NSAppearance(named: .darkAqua)
        case .light: NSAppearance(named: .aqua)
        case .system: nil
        }
        if window.appearance?.name != appearance?.name {
            window.appearance = appearance
        }
        let dark = Self.isDark(theme)
        let top = SpaceTheme.background(of: theme, dark: dark).color
        let bottom = SpaceTheme.backgroundEnd(of: theme, dark: dark).color
        if window.backgroundColor != top {
            window.backgroundColor = top
        }
        page.paintBehind(top, animated: chromeApplied)
        page.accent = (theme ?? .standard).rgb?.color ?? .white
        if let gradient = gradientLayer {
            let old = chromeApplied ? gradient.colors : nil
            Motion.crossFade(
                gradient,
                "colors",
                from: old,
                to: [top.cgColor, bottom.cgColor],
                over: 0.18
            )
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
        }
        if let grain = (split.splitView as? SeamlessSplitView)?.grain {
            Motion.crossFade(
                grain,
                "opacity",
                from: chromeApplied ? grain.opacity : nil,
                to: GrainLayer.opacity(for: theme, dark: dark),
                over: 0.18
            )
        }
    }

    static func isDark(_ theme: SpaceTheme?) -> Bool {
        switch theme?.appearance ?? .dark {
        case .dark: true
        case .light: false
        case .system: NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        }
    }

    func showToast(_ message: String, undo: (TabID, SpaceID?)?) {
        let context = context
        toasts.show(message, undo: undo.map { id, space in { context.undoRoute(id, into: space) } })
    }

    func closePeek() {
        peek.close()
    }

    func openPeek(_ url: URL) {
        peek.open(url)
    }

    var peekWebView: WKWebView? { peek.webView }

    func closePanel() {
        Task { try? await client.closePanel() }
    }

    func focusRename(_ id: String) {
        Task { try? await client.focusRename(tabId: id) }
    }

    func toggleArchive() {
        Task { try? await client.toggleArchive() }
    }

    func toggleSettings() {
        Task { try? await client.toggleSettings() }
    }

    func toggleBoosts() {
        Task { try? await client.toggleBoosts() }
    }

    func boostsChanged() {
        Task { try? await client.boostsChanged() }
    }

    func hover(tab: TabID?, rowTop: Double) {
        context.overlay.preview(in: self, tab: tab, rowTop: rowTop)
    }

    func windowDidResignKey(_: Notification) {
        context.overlay.hidePreview()
    }

    var sidebarFrame: NSRect {
        guard let view = sidebarController?.view else { return .zero }
        return view.convert(view.bounds, to: nil as NSView?)
    }
}

extension RGB {
    var color: NSColor { NSColor(srgbRed: red, green: green, blue: blue, alpha: 1) }
}
