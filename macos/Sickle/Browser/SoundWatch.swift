import WebKit

/// Whether a page can be heard, as WebKit itself knows it. The media script sees only the films and
/// sounds that stand in the page, and not those that a player makes in its code alone.
@MainActor
final class SoundWatch: NSObject {
    private static let key = "_isPlayingAudio"

    private let page: WKWebView
    private let changed: () -> Void
    private nonisolated let isKnown: Bool

    init(_ page: WKWebView, changed: @escaping () -> Void) {
        self.page = page
        self.changed = changed
        isKnown = page.responds(to: NSSelectorFromString(Self.key))
        super.init()
        if isKnown { page.addObserver(self, forKeyPath: Self.key, context: nil) }
    }

    isolated deinit {
        if isKnown { page.removeObserver(self, forKeyPath: Self.key) }
    }

    var isAudible: Bool { isKnown && page.value(forKey: Self.key) as? Bool == true }

    // swiftlint:disable:next block_based_kvo
    override nonisolated func observeValue(
        forKeyPath _: String?, of _: Any?, change _: [NSKeyValueChangeKey: Any]?,
        context _: UnsafeMutableRawPointer?
    ) {
        MainActor.assumeIsolated { changed() }
    }
}
