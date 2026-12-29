import AppKit
import WebKit

/// WebKit's own find, the one Safari uses: it highlights every match, marks the current
/// one with the bouncing indicator and reports how many matches there are and which one
/// is current. It is SPI, so every call checks the selector first and the find bar falls
/// back to the public `find(_:configuration:)` when it is missing.
struct PageFindOptions: OptionSet {
    let rawValue: UInt
    static let caseInsensitive = PageFindOptions(rawValue: 1 << 0)
    static let backwards = PageFindOptions(rawValue: 1 << 3)
    static let wrapAround = PageFindOptions(rawValue: 1 << 4)
    static let showFindIndicator = PageFindOptions(rawValue: 1 << 6)
    static let showHighlight = PageFindOptions(rawValue: 1 << 7)
    static let noIndexChange = PageFindOptions(rawValue: 1 << 8)
    static let determineMatchIndex = PageFindOptions(rawValue: 1 << 9)
}

extension WKWebView {
    private static let findSelector = NSSelectorFromString("_findString:options:maxCount:")
    private static let delegateSelector = NSSelectorFromString("_setFindDelegate:")
    private static let hideSelector = NSSelectorFromString("_hideFindUI")

    var findsWithMatchCount: Bool {
        responds(to: Self.findSelector) && responds(to: Self.delegateSelector)
    }

    func setFindReporter(_ reporter: PageFindReporter?) {
        guard responds(to: Self.delegateSelector) else { return }
        _ = perform(Self.delegateSelector, with: reporter)
    }

    func findMatches(_ string: String, options: PageFindOptions, maxCount: UInt) {
        guard let method = method(for: Self.findSelector) else { return }
        typealias Find = @convention(c) (AnyObject, Selector, NSString, UInt, UInt) -> Void
        let find = unsafeBitCast(method, to: Find.self)
        find(self, Self.findSelector, string as NSString, options.rawValue, maxCount)
    }

    func hideFindMatches() {
        guard responds(to: Self.hideSelector) else { return }
        _ = perform(Self.hideSelector)
    }
}

/// Receives WebKit's find answers: a count and the current match's index, or a miss.
final class PageFindReporter: NSObject {
    var found: (_ string: String, _ matches: Int, _ index: Int) -> Void = { _, _, _ in }
    var missed: (_ string: String) -> Void = { _ in }

    @objc(_webView:didFindMatches:forString:withMatchIndex:)
    func webView(_: WKWebView, didFindMatches matches: UInt, for string: String, index: Int) {
        let count = matches > UInt(Int.max) ? Int.max : Int(matches)
        found(string, count, index)
    }

    @objc(_webView:didCountMatches:forString:)
    func webView(_: WKWebView, didCountMatches matches: UInt, for string: String) {
        let count = matches > UInt(Int.max) ? Int.max : Int(matches)
        found(string, count, -1)
    }

    @objc(_webView:didFailToFindString:)
    func webView(_: WKWebView, didFailToFind string: String) {
        missed(string)
    }
}
