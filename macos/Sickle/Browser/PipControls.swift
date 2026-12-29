import AppKit

final class PipControls: NSView {
    var actions = PipActions()
    private let play = PipButton(symbol: "play.fill", size: 34)
    private let back = PipButton(symbol: "gobackward.10", size: 26)
    private let forward = PipButton(symbol: "goforward.10", size: 26)
    private let close = PipButton(symbol: "xmark", size: 13)
    private let minimise = PipButton(symbol: "minus", size: 13)
    private let backToTab = PipButton(symbol: "arrow.uturn.backward", size: 13)
    private let shade = NSView()
    let scrubber = PipScrubber()

    init() {
        super.init(frame: .zero)
        shade.wantsLayer = true
        shade.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.25).cgColor
        shade.autoresizingMask = [.width, .height]
        addSubview(shade)
        for button in [back, play, forward] {
            addSubview(button)
        }
        for button in [close, minimise, backToTab] {
            button.rounded = true
            addSubview(button)
        }
        addSubview(scrubber)
        scrubber.seek = { [weak self] seconds in self?.actions.seek(seconds) }
        play.action = { [weak self] in self?.actions.toggle() }
        back.action = { [weak self] in self?.actions.back() }
        forward.action = { [weak self] in self?.actions.forward() }
        close.action = { [weak self] in self?.actions.close() }
        minimise.action = { [weak self] in self?.actions.minimise() }
        backToTab.action = { [weak self] in self?.actions.backToTab() }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { nil }

    override func layout() {
        super.layout()
        shade.frame = bounds
        scrubber.frame = NSRect(x: 12, y: 6, width: bounds.width - 24, height: 22)
        let slot = 72.0
        let height = 60.0
        let left = (bounds.width - slot * 3) / 2
        let bottom = ((bounds.height - height) / 2).rounded()
        for (index, button) in [back, play, forward].enumerated() {
            button.frame = NSRect(
                x: left + slot * Double(index),
                y: bottom,
                width: slot,
                height: height
            )
        }
        close.frame = NSRect(x: 10, y: bounds.height - 36, width: 26, height: 26)
        minimise.frame = NSRect(x: bounds.width - 36, y: bounds.height - 36, width: 26, height: 26)
        backToTab.frame = NSRect(x: bounds.width - 70, y: bounds.height - 36, width: 26, height: 26)
    }

    func setPlaying(_ playing: Bool) {
        play.symbol = playing ? "pause.fill" : "play.fill"
    }

    func setProgress(time: Double, duration: Double) {
        scrubber.set(time: time, duration: duration)
    }

    func reveal(_ shown: Bool) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.1
            context.timingFunction = Motion.out
            animator().alphaValue = shown ? 1 : 0
        }
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let hit = super.hitTest(point)
        return hit is PipButton || hit is PipScrubber ? hit : nil
    }
}

final class PipButton: NSView {
    var action: () -> Void = {}
    var rounded = false {
        didSet { needsDisplay = true }
    }

    var symbol: String {
        didSet { needsDisplay = true }
    }

    private let size: Double
    private var pressed = false {
        didSet { needsDisplay = true }
    }

    init(symbol: String, size: Double) {
        self.symbol = symbol
        self.size = size
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { nil }

    override func draw(_: NSRect) {
        if rounded {
            NSColor.black.withAlphaComponent(pressed ? 0.75 : 0.55).setFill()
            NSBezierPath(ovalIn: bounds).fill()
        }
        let white = NSColor.white.withAlphaComponent(pressed ? 0.6 : 1)
        let configuration = NSImage.SymbolConfiguration(pointSize: size, weight: .semibold)
            .applying(.init(paletteColors: [white]))
        guard let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration) else { return }
        let drawn = image.size
        let origin = NSPoint(
            x: (bounds.width - drawn.width) / 2, y: (bounds.height - drawn.height) / 2
        )
        image.draw(
            at: origin, from: NSRect(origin: .zero, size: drawn), operation: .sourceOver,
            fraction: 1
        )
    }

    override func mouseDown(with _: NSEvent) {
        pressed = true
    }

    override func mouseUp(with event: NSEvent) {
        pressed = false
        if bounds.contains(convert(event.locationInWindow, from: nil)) {
            action()
        }
    }
}
