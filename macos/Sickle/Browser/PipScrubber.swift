import AppKit

final class PipScrubber: NSView {
    var seek: (Double) -> Void = { _ in }
    private(set) var time = 0.0
    private(set) var duration = 0.0
    private var dragging: Double?

    func set(time: Double, duration: Double) {
        guard dragging == nil else { return }
        self.time = time
        self.duration = duration
        needsDisplay = true
    }

    nonisolated static func text(_ seconds: Double) -> String {
        let whole = max(0, Int(seconds.rounded(.down)))
        let hours = whole / 3600, minutes = whole / 60 % 60, rest = whole % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, rest)
            : String(format: "%d:%02d", minutes, rest)
    }

    private var labelWidth: Double { duration >= 3600 ? 52 : 36 }

    private var track: NSRect {
        NSRect(
            x: labelWidth + 6, y: bounds.midY - 2,
            width: max(0, bounds.width - 2 * (labelWidth + 6)), height: 4
        )
    }

    private var fraction: Double {
        guard duration > 0 else { return 0 }
        return min(1, max(0, (dragging ?? time) / duration))
    }

    override func draw(_: NSRect) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 10, weight: .medium),
            .foregroundColor: NSColor.white.withAlphaComponent(0.9),
        ]
        let shown = dragging ?? time
        let left = NSAttributedString(string: Self.text(shown), attributes: attributes)
        let right = NSAttributedString(string: Self.text(duration), attributes: attributes)
        left.draw(at: NSPoint(x: 0, y: bounds.midY - left.size().height / 2))
        right.draw(at: NSPoint(
            x: bounds.width - right.size().width, y: bounds.midY - right.size().height / 2
        ))
        let track = track
        NSColor.white.withAlphaComponent(0.3).setFill()
        NSBezierPath(roundedRect: track, xRadius: 2, yRadius: 2).fill()
        var played = track
        played.size.width = track.width * fraction
        NSColor.white.setFill()
        NSBezierPath(roundedRect: played, xRadius: 2, yRadius: 2).fill()
        let knob = NSRect(x: played.maxX - 5, y: track.midY - 5, width: 10, height: 10)
        NSBezierPath(ovalIn: knob).fill()
    }

    private func seconds(at point: NSPoint) -> Double {
        let track = track
        guard track.width > 0, duration > 0 else { return 0 }
        return min(1, max(0, (point.x - track.minX) / track.width)) * duration
    }

    override func mouseDown(with event: NSEvent) {
        dragging = seconds(at: convert(event.locationInWindow, from: nil))
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        dragging = seconds(at: convert(event.locationInWindow, from: nil))
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        let target = seconds(at: convert(event.locationInWindow, from: nil))
        dragging = nil
        time = target
        seek(target)
        needsDisplay = true
    }
}
