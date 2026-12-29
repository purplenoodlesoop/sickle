import AppKit

/// The list of Spaces under the Little window's chevron. It is a panel of Sickle's
/// own rather than an NSMenu: a menu popped from a Little window floating over
/// another application never reaches the screen, so the chevron only flashed.
final class SpacePicker: NSPanel {
    private static var shown: SpacePicker?
    private var monitors: [Any] = []
    private var chosen: (SpaceID) -> Void = { _ in }

    static func show(
        _ spaces: [(SpaceID, String)],
        below anchor: NSView,
        chosen: @escaping (SpaceID) -> Void
    ) {
        shown?.dismiss()
        guard let window = anchor.window, !spaces.isEmpty else { return }
        let picker = SpacePicker(spaces)
        picker.chosen = chosen
        let corner = window.convertToScreen(anchor.convert(anchor.bounds, to: nil))
        let size = picker.frame.size
        var origin = NSPoint(x: corner.minX, y: corner.minY - 4 - size.height)
        if let visible = window.screen?.visibleFrame {
            origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
            origin.y = max(origin.y, visible.minY)
        }
        picker.setFrameOrigin(origin)
        window.addChildWindow(picker, ordered: .above)
        picker.makeKeyAndOrderFront(nil)
        picker.watch()
        shown = picker
    }

    private init(_ spaces: [(SpaceID, String)]) {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .popUpMenu
        hasShadow = true
        backgroundColor = .clear
        isOpaque = false
        isReleasedWhenClosed = false
        becomesKeyOnlyIfNeeded = false
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        contentView = Self.surface(listing: spaces, target: self)
        setContentSize(contentView?.fittingSize ?? .zero)
    }

    private static func surface(
        listing spaces: [(SpaceID, String)],
        target: SpacePicker
    ) -> NSView {
        let surface = NSVisualEffectView()
        surface.material = .menu
        surface.state = .active
        surface.wantsLayer = true
        surface.layer?.cornerRadius = 8
        surface.layer?.cornerCurve = .continuous
        surface.layer?.masksToBounds = true
        let list = NSStackView()
        list.orientation = .vertical
        list.alignment = .leading
        list.spacing = 0
        list.edgeInsets = NSEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        for (id, name) in spaces {
            let row = PickerRow(title: name, target: target, action: #selector(pick(_:)))
            row.identifier = NSUserInterfaceItemIdentifier(id.rawValue)
            list.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: list.widthAnchor, constant: -10).isActive = true
        }
        list.translatesAutoresizingMaskIntoConstraints = false
        surface.addSubview(list)
        NSLayoutConstraint.activate([
            list.topAnchor.constraint(equalTo: surface.topAnchor),
            list.bottomAnchor.constraint(equalTo: surface.bottomAnchor),
            list.leadingAnchor.constraint(equalTo: surface.leadingAnchor),
            list.trailingAnchor.constraint(equalTo: surface.trailingAnchor),
            list.widthAnchor.constraint(greaterThanOrEqualToConstant: 180),
        ])
        return surface
    }

    override var canBecomeKey: Bool { true }

    /// Goes on a click anywhere else, in Sickle or another application, on Escape,
    /// and when it stops being key.
    private func watch() {
        let local = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .keyDown]
        ) { [weak self] event in
            guard let self else { return event }
            if event.type == .keyDown {
                if event.keyCode == 53 {
                    dismiss()
                    return nil
                }
                return event
            }
            if event.window !== self { dismiss() }
            return event
        }
        let global = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.dismiss() }
        }
        monitors = [local, global].compactMap(\.self)
    }

    override func resignKey() {
        super.resignKey()
        dismiss()
    }

    @objc private func pick(_ sender: NSButton) {
        guard let raw = sender.identifier?.rawValue else { return }
        let chosen = chosen
        dismiss()
        chosen(SpaceID(rawValue: raw))
    }

    private func dismiss() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        parent?.removeChildWindow(self)
        orderOut(nil)
        if Self.shown === self { Self.shown = nil }
    }
}

/// One Space in the picker, drawn as a menu item: plain text that takes the
/// selection colour under the pointer.
final class PickerRow: ChromeButton {
    private var hovered = false {
        didSet {
            layer?.backgroundColor = hovered ? NSColor.selectedContentBackgroundColor.cgColor : nil
        }
    }

    convenience init(title: String, target: AnyObject?, action: Selector?) {
        self.init(frame: .zero)
        self.target = target
        self.action = action
        isBordered = false
        focusRingType = .none
        wantsLayer = true
        layer?.cornerRadius = 5
        layer?.cornerCurve = .continuous
        attributedTitle = NSAttributedString(string: "   \(title)", attributes: [
            .font: NSFont.menuFont(ofSize: 0), .foregroundColor: NSColor.labelColor,
        ])
        alignment = .left
        heightAnchor.constraint(equalToConstant: 24).isActive = true
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with _: NSEvent) { hovered = true }
    override func mouseExited(with _: NSEvent) { hovered = false }
}
