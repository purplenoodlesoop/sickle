import AppKit
import WebKit

final class PictureInPicture {
    private(set) var panel: PipPanel?
    private(set) weak var host: TabHost?
    private var minimised: Set<TabID> = []
    private var pinchMonitor: Any?
    private var outsidePinchMonitor: Any?
    var park: (TabHost, _ settled: Bool) -> Void = { _, _ in }
    var backToTab: (TabHost) -> Void = { _ in }

    var isShowing: Bool { panel != nil }

    /// The page moves into a transparent panel at the size it had in its window, and the
    /// panel shows the video where it already sits, scaled, so neither the page nor the
    /// video lays out again on the way in or out. A video partly out of view, or too small
    /// to scale up, is filled to the viewport instead, and then the panel fades in only
    /// once WebKit has presented that layout.
    func open(_ host: TabHost) {
        guard panel == nil, !minimised.contains(host.id) else { return }
        self.host = host
        let panel = present(host, aspect: lastAspect)
        Task { [weak self] in
            let region = await host.videoRegion()
            guard let self, self.panel === panel else { return }
            if let region {
                NSLog("pip: video shown where it is, %@", NSStringFromRect(region))
                filled = false
                lastAspect = region.size
                panel.reshape(to: region.size)
                panel.show(region: region)
            } else {
                NSLog("pip: video out of view, filling the page")
                let aspect = await host.fillVideo()
                guard self.panel === panel else { return }
                filled = true
                lastAspect = aspect
                panel.reshape(to: aspect)
                panel.show(aspect: aspect)
            }
            host.webView.whenLaidOut { [weak self] in
                guard self?.panel === panel else { return }
                panel.arrive()
            }
        }
    }

    private var filled = false
    private var lastAspect = CGSize(width: 16, height: 9)

    private func present(_ host: TabHost, aspect: CGSize) -> PipPanel {
        let panel = PipPanel(aspect: aspect)
        panel.actions = PipActions(
            back: { host.control("back10") },
            toggle: { host.control("toggle") },
            forward: { host.control("forward10") },
            close: { [weak self] in self?.close(pausing: true) },
            minimise: { [weak self] in
                self?.minimised.insert(host.id)
                self?.close(pausing: false)
            },
            seek: { host.seek(to: $0) },
            backToTab: { [weak self] in
                self?.panel?.stay()
                self?.backToTab(host)
            }
        )
        panel.adopt(host.webView)
        panel.setPlaying(host.audible)
        self.panel = panel
        panel.prepare()
        watch(host, panel)
        return panel
    }

    private func watch(_ host: TabHost, _ panel: PipPanel) {
        pinchMonitor = NSEvent.addLocalMonitorForEvents(matching: .magnify) { [weak panel] event in
            guard let panel, panel.frame.contains(NSEvent.mouseLocation) else { return event }
            panel.scale(by: 1 + event.magnification)
            return nil
        }
        outsidePinchMonitor = NSEvent
            .addGlobalMonitorForEvents(matching: .magnify) { [weak panel] in
                guard let panel, panel.frame.contains(NSEvent.mouseLocation) else { return }
                panel.scale(by: 1 + $0.magnification)
            }
    }

    func progressed(_ host: TabHost, _ state: TabHost.Playback) {
        guard self.host === host, let panel else { return }
        panel.setProgress(time: state.time, duration: state.duration)
        if !filled, let region = state.region {
            let shown = region.scaled(by: host.webView.pageZoom)
            panel.reshape(to: shown.size)
            panel.show(region: shown)
        } else if filled, state.size.width > 0, state.size.height > 0 {
            panel.reshape(to: state.size)
            panel.show(aspect: state.size)
        }
    }

    private func unwatch() {
        if let pinchMonitor { NSEvent.removeMonitor(pinchMonitor) }
        if let outsidePinchMonitor { NSEvent.removeMonitor(outsidePinchMonitor) }
        pinchMonitor = nil
        outsidePinchMonitor = nil
    }

    /// The video stays in the panel while it fades; only then does the page leave it.
    /// When the tab itself is coming back into view the panel goes at once, so the page
    /// is in its tab before the window draws. A page that was never laid out again shows
    /// at once; a filled one shows once laid out at the window's size.
    func close(pausing: Bool, animated: Bool = true) {
        guard let panel, let host else { return }
        unwatch()
        self.panel = nil
        self.host = nil
        if pausing { host.control("pause") }
        let settled = !filled
        let finish = { [weak self] in
            panel.release(host.webView)
            host.control("unfill")
            self?.park(host, settled)
        }
        if animated, panel.alphaValue > 0 {
            panel.leave(then: finish)
        } else {
            finish()
        }
    }

    func shown(_ id: TabID) {
        minimised.remove(id)
        guard host?.id == id else { return }
        close(pausing: false, animated: false)
    }

    func released(_ id: TabID) {
        minimised.remove(id)
        guard host?.id == id, let panel else { return }
        unwatch()
        self.panel = nil
        host = nil
        panel.orderOut(nil)
    }

    func mediaChanged(_ host: TabHost) {
        guard self.host === host else { return }
        panel?.setPlaying(host.audible)
    }
}

struct PipActions {
    var back: () -> Void = {}
    var toggle: () -> Void = {}
    var forward: () -> Void = {}
    var close: () -> Void = {}
    var minimise: () -> Void = {}
    var seek: (Double) -> Void = { _ in }
    var backToTab: () -> Void = {}
}

extension NSRect {
    func scaled(by factor: CGFloat) -> NSRect {
        NSRect(x: minX * factor, y: minY * factor, width: width * factor, height: height * factor)
    }
}

extension TabHost {
    /// Where the playing video sits in the page view, in points, when all of it is in view
    /// and it is large enough to show scaled; marks it as the one picture-in-picture shows.
    func videoRegion() async -> NSRect? {
        let value = try? await webView.evaluateJavaScript(
            MediaScript.control("frame"), in: nil, contentWorld: PageScripts.world
        )
        guard let body = value as? [String: Any], let region = Playback.region(body)
        else { return nil }
        return region.scaled(by: webView.pageZoom)
    }

    func fillVideo() async -> CGSize {
        let value = try? await webView.evaluateJavaScript(
            MediaScript.control("fill"), in: nil, contentWorld: PageScripts.world
        )
        guard let body = value as? [String: Any],
              let width = body["w"] as? Double, let height = body["h"] as? Double,
              width > 0, height > 0 else { return CGSize(width: 16, height: 9) }
        return CGSize(width: width, height: height)
    }

    struct Playback {
        var time: Double
        var duration: Double
        var size: CGSize
        /// Where the video sits in the viewport, in CSS pixels, while shown where it is.
        var region: NSRect?

        init(_ body: [String: Any]) {
            time = body["t"] as? Double ?? 0
            duration = body["d"] as? Double ?? 0
            size = CGSize(width: body["w"] as? Double ?? 0, height: body["h"] as? Double ?? 0)
            region = Self.region(body)
        }

        static func region(_ body: [String: Any]) -> NSRect? {
            guard let x = body["x"] as? Double, let y = body["y"] as? Double,
                  let width = body["rw"] as? Double, let height = body["rh"] as? Double,
                  width > 0, height > 0 else { return nil }
            return NSRect(x: x, y: y, width: width, height: height)
        }
    }

    func progress() async -> Playback {
        let value = try? await webView.evaluateJavaScript(
            MediaScript.progress, in: nil, contentWorld: PageScripts.world
        )
        return Playback(value as? [String: Any] ?? [:])
    }

    func seek(to seconds: Double) {
        webView.evaluateJavaScript(MediaScript.seek(to: seconds), in: nil, in: PageScripts.world)
    }
}
