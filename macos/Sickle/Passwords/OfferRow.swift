import AppKit

final class OfferRow: ChromeButton {
    static let height = 40.0

    private let picked: () -> Void
    private let name: NSTextField
    private let detail: NSTextField

    var chosen = false {
        didSet {
            layer?.backgroundColor = chosen ? NSColor.selectedContentBackgroundColor.cgColor : nil
            name.textColor = chosen ? .alternateSelectedControlTextColor : .labelColor
            detail.textColor = chosen ? .alternateSelectedControlTextColor : .secondaryLabelColor
        }
    }

    init(_ row: OfferPanel.Row) {
        picked = row.chosen
        name = NSTextField(labelWithString: row.title)
        detail = NSTextField(labelWithString: row.detail)
        super.init(frame: .zero)
        title = ""
        isBordered = false
        focusRingType = .none
        toolTip = row.hint
        target = self
        action = #selector(pick)
        wantsLayer = true
        layer?.cornerRadius = 5
        layer?.cornerCurve = .continuous
        setAccessibilityLabel("\(row.title), \(row.detail)")
        name.font = .systemFont(ofSize: 13)
        detail.font = .systemFont(ofSize: 11)
        detail.textColor = .secondaryLabelColor
        let text = NSStackView(views: [name, detail])
        text.orientation = .vertical
        text.alignment = .leading
        text.spacing = 1
        for label in [name, detail] {
            label.lineBreakMode = .byTruncatingMiddle
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        }
        text.translatesAutoresizingMaskIntoConstraints = false
        addSubview(text)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: Self.height),
            text.centerYAnchor.constraint(equalTo: centerYAnchor),
            text.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            text.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -8),
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { nil }

    override func hitTest(_ point: NSPoint) -> NSView? {
        super.hitTest(point) == nil ? nil : self
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with _: NSEvent) { chosen = true }
    override func mouseExited(with _: NSEvent) { chosen = false }

    @objc private func pick() { picked() }
}
