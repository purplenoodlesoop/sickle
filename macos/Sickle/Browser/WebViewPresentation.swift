import AppKit
import WebKit

extension WKWebView {
    /// Calls back once the page has laid out at the view's current width and that layout
    /// has reached the screen. A view that moves between windows keeps drawing its old
    /// layout until WebKit lays it out again, so a page moved into or out of
    /// picture-in-picture stays transparent until this fires. The page waits a frame at a
    /// time for its viewport to match, then WebKit's next presentation update confirms the
    /// layer tree arrived. A page that never paints, hidden or throttled, falls back to
    /// the deadline.
    func whenLaidOut(deadline: TimeInterval = 0.5, _ done: @escaping @MainActor () -> Void) {
        var called = false
        let finish = { @MainActor in
            guard !called else { return }
            called = true
            done()
        }
        let width = bounds.width / max(pageZoom, 0.01)
        let script = """
        for (let i = 0; i < 30 && Math.abs(innerWidth - width) > 2; i++) {
          await new Promise(r => requestAnimationFrame(r));
        }
        await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
        """
        callAsyncJavaScript(
            script, arguments: ["width": width], in: nil, in: PageScripts.world
        ) { [weak self] _ in
            guard let self else { return finish() }
            afterPresentation(finish)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + deadline) { finish() }
    }

    private func afterPresentation(_ done: @escaping @MainActor () -> Void) {
        let selector = NSSelectorFromString("_doAfterNextPresentationUpdate:")
        guard responds(to: selector) else { return done() }
        let block: @convention(block) () -> Void = { MainActor.assumeIsolated { done() } }
        _ = perform(selector, with: block)
    }
}
