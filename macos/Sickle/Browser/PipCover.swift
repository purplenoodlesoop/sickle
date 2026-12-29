import AppKit

final class PipCover: NSView {
    var hoverChanged: (Bool) -> Void = { _ in }
    private var tracking: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracking { removeTrackingArea(tracking) }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        )
        addTrackingArea(area)
        tracking = area
    }

    private var pointerHidden = false
    private var previousApp: NSRunningApplication?

    override func mouseEntered(with _: NSEvent) {
        hoverChanged(true)
        guard let window else { return }
        if !NSApp.isActive {
            previousApp = NSWorkspace.shared.frontmostApplication
            window.makeMain()
            window.makeKey()
            let done = NSRunningApplication.current.activate(options: [.activateIgnoringOtherApps])
        } else if !window.isKeyWindow {
            window.makeKey()
        }
    }

    override func mouseExited(with _: NSEvent) {
        hoverChanged(false)
        showPointer()
        if let previousApp, previousApp.bundleIdentifier != Bundle.main.bundleIdentifier {
            previousApp.activate()
        }
        previousApp = nil
    }

    func stay() {
        previousApp = nil
    }

    private func showPointer() {
        guard pointerHidden else { return }
        pointerHidden = false
        NSCursor.unhide()
    }

    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }

    override func magnify(with event: NSEvent) {
        (window as? PipPanel)?.scale(by: 1 + event.magnification)
    }

    override func scrollWheel(with event: NSEvent) {
        guard event.hasPreciseScrollingDeltas else { return }
        if event.phase == .ended || event.phase == .cancelled || event.momentumPhase == .ended {
            showPointer()
            return
        }
        if !pointerHidden, event.phase == .began || event.phase == .changed {
            pointerHidden = true
            NSCursor.hide()
        }
        let sign = event.isDirectionInvertedFromDevice ? 1.0 : -1.0
        (window as? PipPanel)?.pan(by: NSPoint(
            x: sign * event.scrollingDeltaX,
            y: -sign * event.scrollingDeltaY
        ))
    }
}
