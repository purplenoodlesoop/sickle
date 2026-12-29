import AppKit
import WebKit

final class PipPanel: NSPanel {
    static let defaultWidth = 480.0
    static let smallestWidth = 240.0
    static let margin = 16.0
    static let frameName = "Sickle.PictureInPicture"

    private let stage = PipStage()
    var actions = PipActions() {
        didSet { stage.actions = actions }
    }

    init(aspect: CGSize) {
        let ratio = aspect.height / aspect.width
        let size = NSSize(width: Self.defaultWidth, height: (Self.defaultWidth * ratio).rounded())
        super.init(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel, .resizable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        contentAspectRatio = aspect
        minSize = NSSize(width: Self.smallestWidth, height: (Self.smallestWidth * ratio).rounded())
        contentView = stage
        place(size)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .magnify {
            scale(by: 1 + event.magnification)
            return
        }
        super.sendEvent(event)
    }

    private func place(_ size: NSSize) {
        let ratio = size.height / size.width
        if setFrameUsingName(Self.frameName) {
            let width = max(Self.smallestWidth, frame.width)
            let kept = NSSize(width: width, height: (width * ratio).rounded())
            let origin = NSPoint(x: frame.minX, y: frame.maxY - kept.height)
            let limit = (screen ?? NSScreen.main)?.visibleFrame ?? frame
            setFrame(Self.clamped(NSRect(origin: origin, size: kept), to: limit), display: false)
            return
        }
        if let screen = NSScreen.main {
            let visible = screen.visibleFrame
            setFrameOrigin(NSPoint(
                x: visible.maxX - size.width - Self.margin,
                y: visible.minY + Self.margin
            ))
        }
        setFrame(NSRect(origin: frame.origin, size: size), display: false)
    }

    func remember() {
        saveFrame(usingName: Self.frameName)
    }

    func adopt(_ webView: WKWebView) {
        stage.adopt(webView)
    }

    /// Shows `region` of the page, in the page view's points.
    func show(region: NSRect) {
        stage.show(region: region)
    }

    /// Shows the video filled to the page's viewport.
    func show(aspect: CGSize) {
        stage.show(aspect: aspect)
    }

    func release(_ webView: WKWebView) {
        stage.release(webView)
        saveFrame(usingName: Self.frameName)
        orderOut(nil)
    }

    func setPlaying(_ playing: Bool) {
        stage.controls.setPlaying(playing)
    }

    func setProgress(time: Double, duration: Double) {
        stage.controls.setProgress(time: time, duration: duration)
    }

    func stay() {
        stage.stay()
    }

    /// On screen but transparent, so WebKit lays the page out at the panel's size before
    /// anything of it is seen.
    func prepare() {
        alphaValue = 0
        orderFrontRegardless()
    }

    func arrive() {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = PeekOverlay.appearDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            animator().alphaValue = 1
        }
    }

    func leave(then done: @escaping () -> Void) {
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = PeekOverlay.leaveDuration
            animator().alphaValue = 0
        }, completionHandler: done)
    }

    func scale(by factor: Double) {
        guard let screen = screen ?? NSScreen.main else { return }
        let limit = screen.visibleFrame
        let current = frame
        var width = min(max(current.width * factor, minSize.width), limit.width)
        var height = width * contentAspectRatio.height / contentAspectRatio.width
        if height > limit.height {
            height = limit.height
            width = height * contentAspectRatio.width / contentAspectRatio.height
        }
        let origin = NSPoint(
            x: current.midX - width / 2,
            y: current.midY - height / 2
        )
        setFrame(
            Self
                .clamped(
                    NSRect(origin: origin, size: NSSize(width: width, height: height)),
                    to: limit
                ),
            display: true
        )
        remember()
    }

    func reshape(to aspect: CGSize) {
        let wanted = aspect.width / aspect.height
        let current = contentAspectRatio.width / contentAspectRatio.height
        guard abs(wanted - current) > 0.01 else { return }
        contentAspectRatio = aspect
        minSize = NSSize(width: Self.smallestWidth, height: (Self.smallestWidth / wanted).rounded())
        let limit = (screen ?? NSScreen.main)?.visibleFrame ?? frame
        var next = frame
        next.size.height = (frame.width / wanted).rounded()
        next.origin.y = frame.maxY - next.height
        setFrame(Self.clamped(next, to: limit), display: true)
    }

    func pan(by delta: NSPoint) {
        let limit = (screen ?? NSScreen.main)?.visibleFrame ?? frame
        var moved = frame
        moved.origin.x += delta.x
        moved.origin.y += delta.y
        let before = frame.origin
        setFrameOrigin(Self.clamped(moved, to: limit).origin)
        Self.carryPointer(by: NSPoint(x: frame.minX - before.x, y: frame.minY - before.y))
        remember()
    }

    private static func carryPointer(by delta: NSPoint) {
        guard delta.x != 0 || delta.y != 0, let primary = NSScreen.screens.first else { return }
        let mouse = NSEvent.mouseLocation
        let target = CGPoint(x: mouse.x + delta.x, y: primary.frame.height - (mouse.y + delta.y))
        CGWarpMouseCursorPosition(target)
        CGAssociateMouseAndMouseCursorPosition(1)
    }

    private static func clamped(_ rect: NSRect, to limit: NSRect) -> NSRect {
        var rect = rect
        rect.origin.x = min(max(rect.minX, limit.minX), max(limit.minX, limit.maxX - rect.width))
        rect.origin.y = min(max(rect.minY, limit.minY), max(limit.minY, limit.maxY - rect.height))
        return rect
    }
}

final class PipStage: NSView {
    let controls = PipControls()
    private let cover = PipCover()
    private let scaler = PipScaler()
    var actions = PipActions() {
        didSet { controls.actions = actions }
    }

    init() {
        super.init(frame: NSRect(x: 0, y: 0, width: PipPanel.defaultWidth, height: 270))
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor.black.cgColor
        for view in [scaler, cover, controls] as [NSView] {
            view.frame = bounds
            view.autoresizingMask = [.width, .height]
            addSubview(view)
        }
        controls.alphaValue = 0
        cover.hoverChanged = { [weak self] inside in self?.controls.reveal(inside) }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { nil }

    /// The page keeps the size it had in its window, so nothing lays out again on
    /// the way in or out; the panel shows the video's part of it, scaled.
    func adopt(_ webView: WKWebView) {
        let size = webView.frame.size
        webView.removeFromSuperview()
        webView.autoresizingMask = []
        webView.frame = NSRect(origin: .zero, size: size)
        webView.isHidden = false
        scaler.addSubview(webView)
    }

    func show(region: NSRect) {
        guard region.width > 0, region.height > 0, region != scaler.shown else { return }
        scaler.shown = region
    }

    func show(aspect: CGSize) {
        guard let page = scaler.subviews.first?.frame.size else { return }
        show(region: PipScaler.videoRect(in: page, aspect: aspect))
    }

    func release(_ webView: WKWebView) {
        webView.removeFromSuperview()
    }

    func stay() {
        cover.stay()
    }
}
