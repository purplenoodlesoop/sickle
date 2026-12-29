import AppKit

final class LinkLabel {
    private let field = NSTextField(labelWithString: "")
    private let box = PassthroughView()
    private var hide: Task<Void, Never>?

    init(in container: NSView) {
        box.wantsLayer = true
        box.layer?.cornerRadius = 6
        box.layer?.cornerCurve = .continuous
        box.layer?.backgroundColor = NSColor(calibratedWhite: 0.1, alpha: 0.92).cgColor
        box.alphaValue = 0
        field.font = .systemFont(ofSize: 11)
        field.textColor = NSColor(calibratedWhite: 0.92, alpha: 1)
        field.lineBreakMode = .byTruncatingMiddle
        field.maximumNumberOfLines = 1
        box.addSubview(field)
        container.addSubview(box, positioned: .above, relativeTo: nil)
    }

    func show(_ url: URL?, in card: NSRect) {
        hide?.cancel()
        guard let url else {
            hide = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(80))
                guard !Task.isCancelled else { return }
                self?.fade(to: 0)
            }
            return
        }
        field.stringValue = Self.text(for: url)
        field.sizeToFit()
        let maxWidth = max(80, card.width * 0.6)
        let width = min(field.frame.width, maxWidth)
        field.frame = NSRect(x: 8, y: 4, width: width, height: field.frame.height)
        box.frame = NSRect(
            x: card.minX + 6, y: card.minY + 6, width: width + 16, height: field.frame.height + 8
        )
        fade(to: 1)
    }

    private func fade(to alpha: Double) {
        guard box.alphaValue != alpha else { return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.1
            context.timingFunction = Motion.out
            box.animator().alphaValue = alpha
        }
    }

    nonisolated static func text(for url: URL) -> String {
        var text = url.absoluteString
        if let range = text.range(of: "^https?://(www\\.)?", options: .regularExpression) {
            text.removeSubrange(range)
        }
        if text.hasSuffix("/") { text.removeLast() }
        return text
    }
}
