import AppKit

/// Shows one rectangle of the page, the video where it sits or once filled to the
/// viewport, scaled to whatever size the panel has, by keeping its bounds on that
/// rectangle. Flipped like the page, so a rectangle measured from the page's top left
/// applies as it is.
final class PipScaler: NSView {
    override var isFlipped: Bool { true }

    var shown = NSRect.zero {
        didSet { applyBounds() }
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        applyBounds()
    }

    private func applyBounds() {
        guard shown.width > 0, shown.height > 0 else { return }
        bounds = shown
    }

    /// The rectangle a video of `aspect` occupies when it is fitted, as contain, into
    /// a viewport of `page`.
    nonisolated static func videoRect(in page: NSSize, aspect: CGSize) -> NSRect {
        guard page.width > 0, page.height > 0, aspect.width > 0, aspect.height > 0 else {
            return NSRect(origin: .zero, size: page)
        }
        let ratio = aspect.width / aspect.height
        if page.width / page.height > ratio {
            let width = page.height * ratio
            return NSRect(x: (page.width - width) / 2, y: 0, width: width, height: page.height)
        }
        let height = page.width / ratio
        return NSRect(x: 0, y: (page.height - height) / 2, width: page.width, height: height)
    }
}
