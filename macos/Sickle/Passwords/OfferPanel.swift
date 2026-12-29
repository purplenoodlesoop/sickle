import AppKit

/// The user names under a sign-in's field, in the manner of Safari. It is a window of Sickle's own,
/// which the page neither sees nor covers, and never takes the keyboard from the page.
final class OfferPanel: NSPanel {
    struct Row {
        var title: String
        var detail: String
        var hint: String?
        var chosen: () -> Void
    }

    private let buttons: [OfferRow]
    private var watching: [Any] = []
    private var observer: (any NSObjectProtocol)?
    private let ended: () -> Void
    private static let shownRows = 6

    init(_ rows: [Row], ended: @escaping () -> Void) {
        buttons = rows.map(OfferRow.init)
        self.ended = ended
        super.init(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        level = .popUpMenu
        hasShadow = true
        backgroundColor = .clear
        isOpaque = false
        isReleasedWhenClosed = false
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        contentView = surface()
    }

    override var canBecomeKey: Bool { false }

    func show(under field: NSRect, over window: NSWindow) {
        let width = min(max(field.width, 240), 420)
        let height = Double(min(buttons.count, Self.shownRows)) * OfferRow.height + 10
        var frame = NSRect(x: field.minX, y: field.minY - 4 - height, width: width, height: height)
        if let visible = window.screen?.visibleFrame {
            frame.origin.x = min(max(frame.minX, visible.minX), visible.maxX - width)
            if frame.minY < visible.minY { frame.origin.y = field.maxY + 4 }
        }
        setFrame(frame, display: true)
        window.addChildWindow(self, ordered: .above)
        watch(window)
    }

    func dismiss() {
        watching.forEach(NSEvent.removeMonitor)
        watching = []
        observer.map(NotificationCenter.default.removeObserver)
        observer = nil
        parent?.removeChildWindow(self)
        orderOut(nil)
    }

    private func surface() -> NSView {
        let surface = NSVisualEffectView()
        surface.material = .menu
        surface.state = .active
        surface.wantsLayer = true
        surface.layer?.cornerRadius = 8
        surface.layer?.cornerCurve = .continuous
        surface.layer?.masksToBounds = true
        let list = FlippedStack(views: buttons)
        list.orientation = .vertical
        list.spacing = 0
        list.translatesAutoresizingMaskIntoConstraints = false
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = buttons.count > Self.shownRows
        scroll.documentView = list
        scroll.translatesAutoresizingMaskIntoConstraints = false
        surface.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: surface.topAnchor, constant: 5),
            scroll.bottomAnchor.constraint(equalTo: surface.bottomAnchor, constant: -5),
            scroll.leadingAnchor.constraint(equalTo: surface.leadingAnchor, constant: 5),
            scroll.trailingAnchor.constraint(equalTo: surface.trailingAnchor, constant: -5),
            list.topAnchor.constraint(equalTo: scroll.contentView.topAnchor),
            list.leadingAnchor.constraint(equalTo: scroll.contentView.leadingAnchor),
            list.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor),
        ] + buttons.map { $0.widthAnchor.constraint(equalTo: list.widthAnchor) })
        return surface
    }

    /// The arrows choose, Return picks and Escape closes, while every other key goes on to the
    /// page.
    private func watch(_ window: NSWindow) {
        watching = [NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .keyDown, .scrollWheel]
        ) { [weak self, weak window] event in
            guard let self else { return event }
            guard event.type == .keyDown else {
                if event.window !== self { ended() }
                return event
            }
            return event.window === window && press(event.keyCode) ? nil : event
        }].compactMap(\.self)
        observer = NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification, object: window, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.ended() }
        }
    }

    private func press(_ key: UInt16) -> Bool {
        let at = buttons.firstIndex(where: \.chosen)
        switch key {
        case 125: choose(at.map { min($0 + 1, buttons.count - 1) } ?? 0)
        case 126 where at != nil: choose(max((at ?? 0) - 1, 0))
        case 36 where at != nil, 76 where at != nil: at.map { buttons[$0].performClick(nil) }
        case 53: ended()
        default: return false
        }
        return true
    }

    private func choose(_ index: Int) {
        for (at, button) in buttons.enumerated() {
            button.chosen = at == index
        }
        buttons[index].scrollToVisible(buttons[index].bounds)
    }
}

private final class FlippedStack: NSStackView {
    override var isFlipped: Bool { true }
}
