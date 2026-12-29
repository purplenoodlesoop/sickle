import AppKit

final class SeamlessSplitViewController: NSSplitViewController {
    override func loadView() {
        splitView = SeamlessSplitView(frame: .zero)
        splitView.isVertical = true
        splitView.dividerStyle = .thin
        super.loadView()
    }
}

final class SeamlessSplitView: NSSplitView {
    let grain = GrainLayer.make()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.addSublayer(grain)
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        grain.frame = bounds
        CATransaction.commit()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("SeamlessSplitView is created in code")
    }

    override func makeBackingLayer() -> CALayer { CAGradientLayer() }

    override var dividerColor: NSColor { .clear }
}
