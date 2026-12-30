import AppKit

/// What other applications open in Sickle, by the events that macOS sends for it.
final class ExternalLinks: NSObject {
    private var context: AppContext?
    /// The links that Sickle was started with come before there is anything to open them in.
    private var early: [(AppContext) -> Void] = []

    func listen() {
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleGetURL(_:with:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    func start(in context: AppContext) {
        self.context = context
        early.forEach { open in context.store.whenReady { open(context) } }
        early = []
    }

    func take(_ url: URL, from event: NSAppleEventDescriptor?) {
        let sourceApp = Self.sourceApp
        let inFront = Self.isExpectedInFront(event)
        let open = { (context: AppContext) in
            context.openExternal(url, sourceApp: sourceApp, inFront: inFront)
        }
        if let context { context.store.whenReady { open(context) } } else { early.append(open) }
    }

    /// macOS says so with every link but one that was opened to stay behind, as with Command held.
    static func isExpectedInFront(_ event: NSAppleEventDescriptor?) -> Bool {
        let expected = AEKeyword(kAEApplicationActivationExpected)
        return event?.paramDescriptor(forKeyword: expected)?.booleanValue ?? false
    }

    @objc private func handleGetURL(
        _ event: NSAppleEventDescriptor,
        with _: NSAppleEventDescriptor
    ) {
        guard let text = event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))?.stringValue,
              let url = URL(string: text)
        else { return }
        take(url, from: event)
    }

    private static var sourceApp: String? {
        let front = NSWorkspace.shared.frontmostApplication
        guard front?.bundleIdentifier != Bundle.main.bundleIdentifier else { return nil }
        return front?.bundleIdentifier
    }
}
