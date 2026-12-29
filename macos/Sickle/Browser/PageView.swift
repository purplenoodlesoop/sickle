import AppKit
import WebKit

final class PageView: WKWebView {
    var openInBackground: (URL) -> Void = { _ in }
    var extensionMenuItems: () -> [NSMenuItem] = { [] }
    private var pointedLink: URL?
    var usedAt: TimeInterval?
    var lastClick: CGPoint?

    private static let linkAt = """
    ((x, y) => {
      const element = document.elementFromPoint(x, y);
      const link = element && element.closest('a[href]');
      return link ? link.href : '';
    })
    """

    override func mouseDown(with event: NSEvent) {
        use(event)
        super.mouseDown(with: event)
    }

    override func keyDown(with event: NSEvent) {
        use(event)
        super.keyDown(with: event)
    }

    override func rightMouseDown(with event: NSEvent) {
        pointedLink = nil
        let point = convert(event.locationInWindow, from: nil)
        let x = point.x / pageZoom
        let y = (isFlipped ? point.y : bounds.height - point.y) / pageZoom
        evaluateJavaScript(
            "\(Self.linkAt)(\(x), \(y))",
            in: nil,
            in: PageScripts.world
        ) { [weak self] in
            let text = (try? $0.get()) as? String ?? ""
            MainActor.assumeIsolated { self?.pointedLink = text.isEmpty ? nil : URL(string: text) }
        }
        super.rightMouseDown(with: event)
    }

    override func willOpenMenu(_ menu: NSMenu, with event: NSEvent) {
        super.willOpenMenu(menu, with: event)
        let added = extensionMenuItems()
        if !added.isEmpty {
            menu.addItem(.separator())
            for item in added {
                menu.addItem(item)
            }
        }
        guard let index = menu.items.firstIndex(where: {
            $0.identifier?.rawValue == "WKMenuItemIdentifierOpenLinkInNewWindow"
        }) else { return }
        menu.items[index].title = "Open Link in New Tab"
        guard let link = pointedLink else { return }
        let item = NSMenuItem(
            title: "Open Link in Background",
            action: #selector(openPointedLink(_:)),
            keyEquivalent: ""
        )
        item.target = self
        item.representedObject = link
        menu.insertItem(item, at: index + 1)
    }

    @objc private func openPointedLink(_ item: NSMenuItem) {
        (item.representedObject as? URL).map(openInBackground)
    }
}
