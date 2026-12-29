import AppKit
import WebKit

/// Whether somebody at the Mac has just used the page, as the events say that Sickle gave it.
extension PageView {
    var wasJustUsed: Bool {
        usedAt.map { ProcessInfo.processInfo.systemUptime - $0 < 1.5 } ?? false
    }

    var isShown: Bool { window?.isVisible == true && !isHiddenOrHasHiddenAncestor }

    var isInFront: Bool {
        #if DEBUG
            if DevelopmentSnapshot.standsInFront { return isShown }
        #endif
        guard isShown, let window, window.isKeyWindow else { return false }
        return (window.firstResponder as? NSView)?.isDescendant(of: self) == true
    }

    func use(_ event: NSEvent) {
        usedAt = event.timestamp
        guard event.type == .leftMouseDown else {
            lastClick = nil
            return
        }
        let point = convert(event.locationInWindow, from: nil)
        lastClick = CGPoint(x: point.x, y: isFlipped ? point.y : bounds.height - point.y)
    }

    /// A rectangle that counts from the view's top, on the screen and within the view.
    func onScreen(_ spot: CGRect) -> NSRect {
        let y = isFlipped ? spot.minY : bounds.height - spot.maxY
        let within = NSRect(x: spot.minX, y: y, width: spot.width, height: spot.height)
            .intersection(bounds)
        let shown = within.isNull ? NSRect(origin: .zero, size: .zero) : within
        return window?.convertToScreen(convert(shown, to: nil)) ?? .zero
    }
}
