import AppKit
import WebKit

final class LoadingBar {
    private let layer = CALayer()
    private var observations: [NSKeyValueObservation] = []
    private weak var watched: WKWebView?
    private var settle: Task<Void, Never>?
    var color: NSColor = .white {
        didSet { layer.backgroundColor = color.cgColor; layer.shadowColor = color.cgColor }
    }

    static let thickness = 2.0

    init(in host: CALayer) {
        layer.anchorPoint = .zero
        layer.cornerRadius = Self.thickness / 2
        layer.opacity = 0
        layer.shadowOpacity = 0
        layer.shadowRadius = 6
        layer.shadowOffset = .zero
        host.addSublayer(layer)
    }

    func layout(in bounds: CGRect) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.position = CGPoint(x: bounds.minX, y: bounds.maxY - Self.thickness)
        layer.bounds.size.height = Self.thickness
        if watched?.isLoading == true, let watched {
            layer.bounds.size.width = bounds.width * Self.fraction(of: watched.estimatedProgress)
        }
        CATransaction.commit()
        width = bounds.width
    }

    private var width = 0.0

    func watch(_ webView: WKWebView?) {
        guard watched !== webView else { return }
        observations = []
        settle?.cancel()
        watched = webView
        guard let webView else {
            hide()
            return
        }
        observations = [
            webView.observe(\.estimatedProgress) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.advance(to: view.estimatedProgress) }
            },
            webView.observe(\.isLoading) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.loadingChanged(view.isLoading) }
            },
        ]
        if webView.isLoading {
            show(from: webView.estimatedProgress)
        } else {
            hide()
        }
    }

    private static func fraction(of progress: Double) -> Double {
        0.08 + 0.92 * min(max(progress, 0), 1)
    }

    private func show(from progress: Double) {
        settle?.cancel()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.bounds.size.width = width * Self.fraction(of: progress)
        layer.shadowOpacity = 0
        layer.opacity = 1
        CATransaction.commit()
    }

    private func advance(to progress: Double) {
        guard watched?.isLoading == true else { return }
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.1)
        layer.bounds.size.width = width * Self.fraction(of: progress)
        CATransaction.commit()
    }

    private func loadingChanged(_ loading: Bool) {
        if loading {
            show(from: watched?.estimatedProgress ?? 0)
        } else {
            finish()
        }
    }

    private func finish() {
        settle?.cancel()
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.1)
        layer.bounds.size.width = width
        layer.shadowOpacity = 0.9
        CATransaction.commit()
        settle = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(100))
            guard !Task.isCancelled else { return }
            self?.hide()
        }
    }

    private func hide() {
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.1)
        layer.opacity = 0
        layer.shadowOpacity = 0
        CATransaction.commit()
    }
}
