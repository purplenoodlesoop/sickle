import AppKit
import WebKit

final class ExtensionHost: NSObject, WKWebExtensionControllerDelegate {
    unowned let context: AppContext
    var anchor: (view: NSView, rect: NSRect)?

    enum Failure: Error {
        case noWindow
        case noOptionsPage
        case noAnchor
    }

    init(context: AppContext) {
        self.context = context
        super.init()
        context.extensions.controller.delegate = self
    }

    private var windows: [BrowserWindowController] {
        context.windows.controllers.filter { $0.space?.isPrivate != true }
    }

    private var littleWindows: [LittleWindowController] {
        context.windows.little.filter(\.madeByExtension)
    }

    func webExtensionController(
        _: WKWebExtensionController,
        openWindowsFor _: WKWebExtensionContext
    ) -> [any WKWebExtensionWindow] {
        windows + littleWindows
    }

    func webExtensionController(
        _: WKWebExtensionController,
        focusedWindowFor _: WKWebExtensionContext
    ) -> (any WKWebExtensionWindow)? {
        if let little = context.windows.keyLittle, little.madeByExtension { return little }
        return context.windows.standard
    }

    func webExtensionController(
        _: WKWebExtensionController,
        openNewTabUsing configuration: WKWebExtension.TabConfiguration,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any WKWebExtensionTab)?, (any Error)?) -> Void
    ) {
        let window = configuration.window as? BrowserWindowController ?? context.windows.standard
        guard let space = window?.spaceID else {
            completionHandler(nil, Failure.noWindow)
            return
        }
        let tab = Tab(url: configuration.url ?? URLGuess.blank, at: Date())
        Task {
            await context.store.send(.tab(.open(
                tab,
                in: space,
                select: configuration.shouldBeActive
            )))
            guard let host = context.registry.ensure(tab.id) else {
                completionHandler(nil, Failure.noWindow)
                return
            }
            completionHandler(host, nil)
        }
    }

    func webExtensionController(
        _: WKWebExtensionController,
        openNewWindowUsing configuration: WKWebExtension.WindowConfiguration,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any WKWebExtensionWindow)?, (any Error)?) -> Void
    ) {
        let first = configuration.tabURLs.first
            ?? (configuration.tabs.first as? TabHost)?.webView.url
        guard let little = context.windows.openLittle(
            first, sourceApp: nil, forExtensions: true, focusing: configuration.shouldBeFocused
        ) else {
            completionHandler(nil, Failure.noWindow)
            return
        }
        if let window = little.window {
            window.setFrame(Self.frame(window.frame, asking: configuration.frame), display: true)
        }
        completionHandler(little, nil)
    }

    nonisolated static func frame(_ current: CGRect, asking wanted: CGRect) -> CGRect {
        let given: (CGFloat) -> Bool = { $0.isFinite && abs($0) < 1_000_000 }
        var frame = current
        let size = wanted.size, origin = wanted.origin
        if given(size.width), size.width > 0 { frame.size.width = size.width }
        if given(size.height), size.height > 0 { frame.size.height = size.height }
        if given(origin.x) { frame.origin.x = origin.x }
        if given(origin.y) { frame.origin.y = origin.y }
        return frame
    }

    func webExtensionController(
        _: WKWebExtensionController,
        openOptionsPageFor extensionContext: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        guard let url = extensionContext.optionsPageURL else {
            completionHandler(Failure.noOptionsPage)
            return
        }
        context.open(url, in: context.windows.standard?.spaceID)
        completionHandler(nil)
    }

    func webExtensionController(
        _: WKWebExtensionController,
        promptForPermissions permissions: Set<WKWebExtension.Permission>,
        in _: (any WKWebExtensionTab)?,
        for extensionContext: WKWebExtensionContext,
        completionHandler: @escaping (Set<WKWebExtension.Permission>, Date?) -> Void
    ) {
        let lines = PermissionWording.lines(
            permissions: permissions.map(\.rawValue).sorted(), patterns: []
        )
        ask(extensionContext, lines: lines) { [weak self] granted in
            for permission in permissions {
                self?.remember(.permission, permission.rawValue, granted, extensionContext)
            }
            completionHandler(granted ? permissions : [], nil)
        }
    }

    func webExtensionController(
        _: WKWebExtensionController,
        promptForPermissionToAccess urls: Set<URL>,
        in _: (any WKWebExtensionTab)?,
        for extensionContext: WKWebExtensionContext,
        completionHandler: @escaping (Set<URL>, Date?) -> Void
    ) {
        let lines = PermissionWording.lines(
            permissions: [], patterns: urls.map(\.absoluteString).sorted()
        )
        ask(extensionContext, lines: lines) { [weak self] granted in
            for url in urls {
                self?.remember(.url, url.absoluteString, granted, extensionContext)
            }
            completionHandler(granted ? urls : [], nil)
        }
    }

    func webExtensionController(
        _: WKWebExtensionController,
        promptForPermissionMatchPatterns patterns: Set<WKWebExtension.MatchPattern>,
        in _: (any WKWebExtensionTab)?,
        for extensionContext: WKWebExtensionContext,
        completionHandler: @escaping (Set<WKWebExtension.MatchPattern>, Date?) -> Void
    ) {
        let lines = PermissionWording.lines(
            permissions: [], patterns: patterns.map(\.string).sorted()
        )
        ask(extensionContext, lines: lines) { [weak self] granted in
            for pattern in patterns {
                self?.remember(.pattern, pattern.string, granted, extensionContext)
            }
            completionHandler(granted ? patterns : [], nil)
        }
    }

    private func remember(
        _ kind: RuntimeAnswer.Kind,
        _ value: String,
        _ granted: Bool,
        _ extensionContext: WKWebExtensionContext
    ) {
        context.extensions.remember(
            RuntimeAnswer(kind: kind, value: value, granted: granted), for: extensionContext
        )
    }

    private func ask(
        _ extensionContext: WKWebExtensionContext,
        lines: [String],
        then: @escaping (Bool) -> Void
    ) {
        let offer = ExtensionOffer(
            name: extensionContext.webExtension.displayName ?? "Extension",
            version: "",
            lines: lines
        )
        let window = context.windows.current?.window
        Task { await then(PermissionSheet.ask(offer, verb: "Allow", on: window)) }
    }

    func webExtensionController(
        _: WKWebExtensionController,
        didUpdate _: WKWebExtension.Action,
        forExtensionContext _: WKWebExtensionContext
    ) {
        context.extensions.changed()
    }

    func webExtensionController(
        _: WKWebExtensionController,
        presentActionPopup action: WKWebExtension.Action,
        for _: WKWebExtensionContext,
        completionHandler: @escaping ((any Error)?) -> Void
    ) {
        guard let popover = action.popupPopover, let anchor else {
            NSLog("extensions: no popup or anchor for %@", action.label)
            completionHandler(Failure.noAnchor)
            return
        }
        popover.behavior = .transient
        popover.show(relativeTo: anchor.rect, of: anchor.view, preferredEdge: .maxX)
        NSLog(
            "extensions: popup %@ shown=%d anchor=%@ inWindow=%d",
            action.label, popover.isShown ? 1 : 0, NSStringFromRect(anchor.rect),
            anchor.view.window != nil ? 1 : 0
        )
        completionHandler(nil)
    }
}

enum PermissionSheet {
    static func ask(_ offer: ExtensionOffer, verb: String, on window: NSWindow?) async -> Bool {
        let alert = NSAlert()
        let version = offer.version.isEmpty ? "" : " \(offer.version)"
        alert.messageText = "\(verb) \(offer.name)\(version)?"
        alert.informativeText = offer.lines.isEmpty
            ? "It asks for no permissions."
            : "It asks to:\n" + offer.lines.map { "• \($0)" }.joined(separator: "\n")
        alert.addButton(withTitle: verb)
        alert.addButton(withTitle: "Cancel")
        if let window {
            return await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
        }
        return alert.runModal() == .alertFirstButtonReturn
    }
}
