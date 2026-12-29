import AppKit
import WebKit

final class PageContainer: NSViewController, NSSplitViewDelegate {
    static let inset = NSEdgeInsets(top: 8, left: 4, bottom: 8, right: 8)
    static let cornerRadius = 10.0
    private(set) var current: [WKWebView] = []
    private var splitRoot: NSView?
    private var layout: SplitLayout = .row
    var fractionsChanged: ([Double]) -> Void = { _ in }
    var resizeTask: Task<Void, Never>?
    var shares: [ObjectIdentifier: [Double]] = [:]
    var dragging = false
    var snapped: Set<ObjectIdentifier> = []

    var focusedWebView: WKWebView? { current.first }

    private let shadow = NSView()
    private let hairline = PassthroughView()
    private var loadingBar: LoadingBar?
    private var linkLabel: LinkLabel?
    var accent: NSColor = .white {
        didSet { loadingBar?.color = accent }
    }

    override func loadView() {
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 1000, height: 800))
        container.wantsLayer = true
        view = container
        for card in [shadow, hairline] {
            card.wantsLayer = true
            card.frame = contentFrame
            card.autoresizingMask = [.width, .height]
            card.layer?.cornerRadius = Self.cornerRadius
            card.layer?.cornerCurve = .continuous
            container.addSubview(card)
        }
        shadow.layer?.shadowColor = NSColor.black.cgColor
        shadow.layer?.shadowOpacity = 0.35
        shadow.layer?.shadowRadius = 12
        shadow.layer?.shadowOffset = CGSize(width: 0, height: -2)
        hairline.layer?.borderColor = NSColor(calibratedWhite: 1, alpha: 0.08).cgColor
        hairline.layer?.borderWidth = 1
        if let layer = hairline.layer {
            let bar = LoadingBar(in: layer)
            bar.color = accent
            bar.layout(in: hairline.bounds)
            loadingBar = bar
        }
        linkLabel = LinkLabel(in: hairline)
    }

    func showLink(_ url: URL?) {
        linkLabel?.show(url, in: hairline.bounds)
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        let size = contentFrame.size
        if size.width > 0, size.height > 0 { TabHost.pageSize = size }
        loadingBar?.layout(in: hairline.bounds)
        shadow.layer?.shapeShadow(cornerRadius: Self.cornerRadius)
    }

    private var contentFrame: NSRect {
        let inset = Self.inset
        return NSRect(
            x: inset.left,
            y: inset.bottom,
            width: max(0, view.bounds.width - inset.left - inset.right),
            height: max(0, view.bounds.height - inset.top - inset.bottom)
        )
    }

    func paintBehind(_ color: NSColor, animated: Bool = false) {
        guard let layer = shadow.layer else { return }
        let old = animated ? layer.backgroundColor : nil
        Motion.crossFade(layer, "backgroundColor", from: old, to: color.cgColor, over: 0.18)
    }

    func show(_ webView: WKWebView?) {
        show(webView.map { [$0] } ?? [], layout: .row, fractions: [])
    }

    func show(_ webViews: [WKWebView], layout: SplitLayout, fractions: [Double]) {
        guard current != webViews || self.layout != layout else { return }
        splitRoot?.removeFromSuperview()
        splitRoot = nil
        for subview in view.subviews where subview !== shadow && subview !== hairline {
            subview.isHidden = true
        }
        current = webViews
        self.layout = layout
        shadow.isHidden = webViews.isEmpty
        hairline.isHidden = webViews.isEmpty
        if webViews.count == 1 {
            keepWarm(webViews[0])
        } else if let root = build(
            webViews,
            layout: layout,
            fractions: fractions,
            in: contentFrame
        ) {
            Self.round(root)
            root.autoresizingMask = [.width, .height]
            view.addSubview(root, positioned: .below, relativeTo: hairline)
            splitRoot = root
        }
        if let first = webViews.first {
            view.window?.makeFirstResponder(first)
        }
        loadingBar?.watch(webViews.first)
        showLink(nil)
    }

    /// Puts a page back from picture-in-picture: at once when `settled` at its old size,
    /// otherwise transparent until laid out at the window's size.
    func park(_ webView: WKWebView, settled: Bool) {
        guard webView.superview !== view else { return }
        let same = settled && webView.frame.size == contentFrame.size
        webView.removeFromSuperview()
        webView.frame = contentFrame
        webView.autoresizingMask = [.width, .height]
        Self.round(webView)
        webView.isHidden = !current.contains(webView)
        view.addSubview(webView, positioned: .below, relativeTo: hairline)
        if current.first === webView { view.window?.makeFirstResponder(webView) }
        webView.alphaValue = same ? 1 : 0
        if !same { DispatchQueue.main.async { webView.whenLaidOut { webView.alphaValue = 1 } } }
    }

    private func keepWarm(_ webView: WKWebView) {
        if webView.superview !== view {
            webView.removeFromSuperview()
            webView.frame = contentFrame
            webView.autoresizingMask = [.width, .height]
            Self.round(webView)
            view.addSubview(webView, positioned: .below, relativeTo: hairline)
        }
        webView.isHidden = false
    }

    private static func round(_ view: NSView) {
        view.wantsLayer = true
        view.layer?.cornerRadius = cornerRadius
        view.layer?.cornerCurve = .continuous
        view.layer?.masksToBounds = true
    }

    private func build(
        _ webViews: [WKWebView],
        layout: SplitLayout,
        fractions: [Double],
        in frame: NSRect
    ) -> NSView? {
        switch (webViews.count, layout) {
        case (0, _):
            return nil
        case (1, _):
            webViews[0].frame = frame
            return webViews[0]
        case (_, .row):
            return splitView(webViews, vertical: true, fractions: fractions, in: frame)
        case (_, .grid):
            let half = (webViews.count + 1) / 2
            let (topFrame, bottomFrame) = Self.halves(of: frame, vertical: false, fraction: 0.5)
            let top = splitView(
                Array(webViews.prefix(half)),
                vertical: true,
                fractions: [],
                in: topFrame
            )
            let bottom = splitView(
                Array(webViews.suffix(from: half)), vertical: true, fractions: [], in: bottomFrame
            )
            return splitView([top, bottom], vertical: false, fractions: fractions, in: frame)
        }
    }

    private func splitView(
        _ views: [NSView],
        vertical: Bool,
        fractions: [Double],
        in frame: NSRect
    ) -> NSView {
        guard views.count > 1 else {
            views[0].frame = frame
            return views[0]
        }
        let split = NSSplitView(frame: frame)
        split.isVertical = vertical
        split.dividerStyle = .thin
        split.delegate = self
        let usable = fractions.count == views.count - 1
            && fractions.allSatisfy { $0 >= 0.05 }
            && fractions.reduce(0, +) <= 0.95
        let shares = usable
            ? fractions + [1 - fractions.reduce(0, +)]
            : Array(repeating: 1.0 / Double(views.count), count: views.count)
        self.shares[ObjectIdentifier(split)] = shares
        for view in views {
            view.translatesAutoresizingMaskIntoConstraints = true
            split.addSubview(view)
        }
        distribute(split)
        return split
    }
}

extension PageContainer {
    static func halves(
        of frame: NSRect,
        vertical: Bool,
        fraction: Double
    ) -> (NSRect, NSRect) {
        if vertical {
            let w = frame.width * fraction
            return (
                NSRect(x: 0, y: 0, width: w, height: frame.height),
                NSRect(x: w, y: 0, width: frame.width - w, height: frame.height)
            )
        }
        let h = frame.height * fraction
        return (
            NSRect(x: 0, y: h, width: frame.width, height: frame.height - h),
            NSRect(x: 0, y: 0, width: frame.width, height: h)
        )
    }

    func distribute(_ split: NSSplitView) {
        guard let shares = shares[ObjectIdentifier(split)] else { return }
        let divider = split.dividerThickness
        let bounds = split.bounds
        let total = (split.isVertical ? bounds.width : bounds.height) - divider *
            Double(shares.count - 1)
        var offset = 0.0
        for (view, share) in zip(split.subviews, shares) {
            let length = max(0, share * total)
            view.frame = split.isVertical
                ? NSRect(x: offset, y: 0, width: length, height: bounds.height)
                : NSRect(x: 0, y: offset, width: bounds.width, height: length)
            offset += length + divider
        }
    }
}

final class PassthroughView: NSView {
    override func hitTest(_: NSPoint) -> NSView? { nil }
}
