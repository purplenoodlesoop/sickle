import AppKit
import WebKit

/// Find in page: every match highlighted, the current one marked, and "3 of 27" saying
/// how many there are and which one is shown. Enter, ↓ or ⌘G go to the next match;
/// ⇧Enter, ↑ or ⇧⌘G to the previous; Escape closes the bar and clears the highlights.
/// The query stays while the window lives, so ⌘F brings the last search back.
final class FindBar: NSView, NSSearchFieldDelegate {
    static let maxCount: UInt = 1000
    private let field = NSSearchField()
    private let status = NSTextField(labelWithString: "")
    private let matchCase = NSButton(title: "Aa", target: nil, action: nil)
    private let reporter = PageFindReporter()
    private weak var searched: WKWebView?
    private var finding = false
    private var pending: Bool?
    var target: () -> WKWebView? = { nil }
    var closed: () -> Void = {}

    var query: String { field.stringValue }

    init() {
        super.init(frame: NSRect(x: 0, y: 0, width: 400, height: 36))
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = NSColor.windowBackgroundColor.withAlphaComponent(0.97).cgColor
        layer?.borderColor = NSColor.separatorColor.cgColor
        layer?.borderWidth = 1
        shadow = NSShadow()
        shadow?.shadowBlurRadius = 10
        shadow?.shadowColor = NSColor.black.withAlphaComponent(0.25)
        field.delegate = self
        field.placeholderString = "Find in page"
        field.sendsSearchStringImmediately = true
        field.sendsWholeSearchString = false
        field.focusRingType = .none
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        status.font = .monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        status.textColor = .secondaryLabelColor
        status.alignment = .right
        status.setContentCompressionResistancePriority(.required, for: .horizontal)
        matchCase.setButtonType(.pushOnPushOff)
        matchCase.bezelStyle = .accessoryBarAction
        matchCase.controlSize = .small
        matchCase.font = .systemFont(ofSize: 11, weight: .semibold)
        matchCase.toolTip = "Match case"
        matchCase.target = self
        matchCase.action = #selector(caseChanged)
        reporter.found = { [weak self] string, matches, index in
            MainActor.assumeIsolated { self?.found(string, matches: matches, index: index) }
        }
        reporter.missed = { [weak self] string in
            MainActor.assumeIsolated { self?.found(string, matches: 0, index: -1) }
        }
        layout(bar())
    }

    private func bar() -> NSStackView {
        let bar = NSStackView()
        bar.orientation = .horizontal
        bar.spacing = 4
        bar.edgeInsets = NSEdgeInsets(top: 4, left: 8, bottom: 4, right: 6)
        bar.addArrangedSubview(field)
        bar.addArrangedSubview(status)
        bar.addArrangedSubview(matchCase)
        bar.addArrangedSubview(button("Previous (⇧⌘G)", symbol: "chevron.up", #selector(previous)))
        bar.addArrangedSubview(button("Next (⌘G)", symbol: "chevron.down", #selector(next)))
        bar.addArrangedSubview(button("Done (Esc)", symbol: "xmark", #selector(done)))
        return bar
    }

    private func layout(_ bar: NSStackView) {
        bar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: topAnchor),
            bar.bottomAnchor.constraint(equalTo: bottomAnchor),
            bar.leadingAnchor.constraint(equalTo: leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: trailingAnchor),
            field.widthAnchor.constraint(greaterThanOrEqualToConstant: 180),
            status.widthAnchor.constraint(greaterThanOrEqualToConstant: 64),
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("FindBar is created in code")
    }

    func focus() {
        window?.makeFirstResponder(field)
        field.selectText(nil)
    }

    /// Searches for `text` from outside the bar, as ⌘E does with the selection.
    func use(_ text: String) {
        field.stringValue = text
        find(backwards: false)
    }

    private func button(_ title: String, symbol: String, _ action: Selector) -> NSButton {
        let button = NSButton(title: "", target: self, action: action)
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        button.toolTip = title
        button.bezelStyle = .accessoryBarAction
        button.controlSize = .small
        return button
    }

    func controlTextDidChange(_: Notification) {
        find(backwards: false, stepping: false)
    }

    func control(_: NSControl, textView _: NSTextView, doCommandBy selector: Selector) -> Bool {
        switch selector {
        case #selector(NSResponder.insertNewline(_:)):
            find(backwards: NSApp.currentEvent?.modifierFlags.contains(.shift) ?? false)
        case #selector(NSResponder.moveDown(_:)):
            find(backwards: false)
        case #selector(NSResponder.moveUp(_:)):
            find(backwards: true)
        case #selector(NSResponder.cancelOperation(_:)):
            done()
        default:
            return false
        }
        return true
    }

    @objc func previous() { find(backwards: true) }
    @objc func next() { find(backwards: false) }
    @objc private func caseChanged() { find(backwards: false, stepping: false) }

    @objc private func done() {
        closed()
    }

    /// Takes the highlights off the page, leaving the query for the next ⌘F.
    func clear() {
        searched?.hideFindMatches()
        searched?.setFindReporter(nil)
        searched = nil
    }

    /// Searches the shown page again for the kept query, highlighting its matches.
    func rerun() {
        clear()
        find(backwards: false, stepping: false)
    }

    /// Runs the search again on whatever page the window now shows, so switching tabs
    /// with the bar open moves the highlights to the new page.
    func refresh() {
        guard !isHidden, superview != nil, target() !== searched else { return }
        clear()
        find(backwards: false, stepping: false)
    }

    private func find(backwards: Bool, stepping: Bool = true) {
        let text = field.stringValue
        guard let webView = target() else { return }
        if searched !== webView { clear() }
        guard !text.isEmpty else {
            webView.hideFindMatches()
            show(nil)
            return
        }
        guard !finding else {
            pending = backwards
            return
        }
        finding = true
        searched = webView
        let sensitive = matchCase.state == .on
        if webView.findsWithMatchCount {
            webView.setFindReporter(reporter)
            var options: PageFindOptions = [
                .wrapAround, .showHighlight, .showFindIndicator, .determineMatchIndex,
            ]
            if !sensitive { options.insert(.caseInsensitive) }
            if backwards { options.insert(.backwards) }
            if !stepping { options.insert(.noIndexChange) }
            webView.findMatches(text, options: options, maxCount: Self.maxCount)
            return
        }
        let configuration = WKFindConfiguration()
        configuration.caseSensitive = sensitive
        configuration.wraps = true
        configuration.backwards = backwards
        webView.find(text, configuration: configuration) { [weak self] result in
            MainActor.assumeIsolated {
                self?.found(text, matches: result.matchFound ? 1 : 0, index: -2)
            }
        }
    }

    private func found(_ string: String, matches: Int, index: Int) {
        finding = false
        if let backwards = pending {
            pending = nil
            find(backwards: backwards, stepping: false)
            return
        }
        guard string == field.stringValue else { return }
        show((matches, index))
    }

    private func show(_ result: (matches: Int, index: Int)?) {
        guard let (matches, index) = result else {
            status.stringValue = ""
            field.textColor = .labelColor
            return
        }
        let total = matches > Int(Self.maxCount) ? "\(Self.maxCount)+" : "\(matches)"
        status.stringValue = switch (matches, index) {
        case (0, _): "No matches"
        case (_, -2): "Found"
        case (_, ..<0): matches == 1 ? "1 match" : "\(total) matches"
        default: "\(index + 1) of \(total)"
        }
        status.textColor = matches == 0 ? .systemRed : .secondaryLabelColor
        field.textColor = matches == 0 ? .systemRed : .labelColor
    }
}
