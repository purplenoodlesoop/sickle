import AppKit
import WebKit

final class LittleChrome: NSView {
    struct Actions {
        var back: () -> Void = {}
        var forward: () -> Void = {}
        var openBar: () -> Void = {}
        var spaces: () -> [(SpaceID, String)] = { [] }
        var moveToMain: (SpaceID?) -> Void = { _ in }
        var close: () -> Void = {}
    }

    var actions = Actions()
    private let address = ChromeButton()
    private let back = ChromeButton()
    private let forward = ChromeButton()

    init(webView: WKWebView) {
        super.init(frame: .zero)
        let bar = NSStackView()
        bar.orientation = .horizontal
        bar.spacing = 6
        bar.edgeInsets = NSEdgeInsets(top: 5, left: 78, bottom: 5, right: 8)
        configure(back, symbol: "chevron.left", title: "Back", action: #selector(goBack))
        configure(forward, symbol: "chevron.right", title: "Forward", action: #selector(goForward))
        configureAddress()
        bar.addArrangedSubview(back)
        bar.addArrangedSubview(forward)
        bar.addArrangedSubview(address)
        let open = button("Open in Sickle", symbol: "macwindow", action: #selector(openIn))
        open.toolTip = "Open in Sickle by your routing rules"
        bar.addArrangedSubview(open)
        let choose = ChromeButton()
        configure(
            choose,
            symbol: "chevron.down",
            title: "Open in a Space",
            action: #selector(chooseIn)
        )
        bar.addArrangedSubview(choose)
        bar.setCustomSpacing(0, after: open)
        bar.addArrangedSubview(button("Close", symbol: "xmark", action: #selector(closeWindow)))
        bar.translatesAutoresizingMaskIntoConstraints = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)
        addSubview(webView)
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: topAnchor),
            bar.leadingAnchor.constraint(equalTo: leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: trailingAnchor),
            bar.heightAnchor.constraint(equalToConstant: 38),
            webView.topAnchor.constraint(equalTo: bar.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("LittleChrome is created in code")
    }

    func show(url: URL?, canGoBack: Bool, canGoForward: Bool) {
        back.isEnabled = canGoBack
        forward.isEnabled = canGoForward
        address.title = Self.display(url)
    }

    nonisolated static func display(_ url: URL?) -> String {
        guard let url, url != URLGuess.blank else { return "Search or enter address" }
        return url.absoluteString
    }

    private func configureAddress() {
        address.bezelStyle = .accessoryBarAction
        address.controlSize = .small
        address.font = .systemFont(ofSize: 12)
        address.alignment = .left
        address.lineBreakMode = .byTruncatingTail
        address.target = self
        address.action = #selector(openBar)
        address.toolTip = "Open the Command Bar"
        address.setContentHuggingPriority(.defaultLow, for: .horizontal)
        address.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    private func configure(_ button: NSButton, symbol: String, title: String, action: Selector) {
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        button.title = ""
        button.target = self
        button.action = action
        button.bezelStyle = .accessoryBarAction
        button.controlSize = .small
        button.toolTip = title
    }

    private func button(_ title: String, symbol: String, action: Selector) -> ChromeButton {
        let button = ChromeButton(title: title, target: self, action: action)
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        button.imagePosition = .imageLeading
        button.bezelStyle = .accessoryBarAction
        button.controlSize = .small
        return button
    }

    @objc private func openBar() { actions.openBar() }
    @objc private func goBack() { actions.back() }
    @objc private func goForward() { actions.forward() }
    @objc private func closeWindow() { actions.close() }

    @objc private func openIn() {
        actions.moveToMain(nil)
    }

    @objc private func chooseIn(_ sender: NSButton) {
        SpacePicker.show(actions.spaces(), below: sender) { [weak self] space in
            self?.actions.moveToMain(space)
        }
    }
}

/// A header button that answers the click that also brings its window forward. The
/// Little window is a panel that is often not key when it is clicked, as when it
/// floats over another application; a plain button there lit up on that first click
/// without acting, so Open in Sickle seemed to flash and do nothing.
class ChromeButton: NSButton {
    override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }

    convenience init(title: String, target: AnyObject?, action: Selector?) {
        self.init(frame: .zero)
        self.title = title
        self.target = target
        self.action = action
    }
}
