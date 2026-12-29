import AppKit

final class ToastPresenter {
    private weak var container: NSView?
    private var shown: NSView?
    private var hide: Task<Void, Never>?
    private var undo: (() -> Void)?

    init(in container: NSView) {
        self.container = container
    }

    func show(
        _ message: String, undo action: (() -> Void)?, button: String = "Undo",
        life lasting: Double? = nil
    ) {
        guard let container else { return }
        dismiss(animated: false)
        undo = action
        let toast = Self.make(message, button: action == nil ? nil : button, target: self)
        let origin = NSPoint(
            x: container.bounds.maxX - toast.frame.width - 14,
            y: container.bounds.maxY - toast.frame.height - 14
        )
        toast.frame.origin = NSPoint(x: origin.x + 16, y: origin.y)
        toast.autoresizingMask = [.minXMargin, .minYMargin]
        toast.alphaValue = 0
        container.addSubview(toast, positioned: .above, relativeTo: nil)
        shown = toast
        let life = lasting ?? (action == nil ? 2.5 : 5.0)
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.16
            context.timingFunction = Motion.out
            toast.animator().alphaValue = 1
            toast.animator().frame.origin = origin
        }
        Self.runLifeBar(in: toast, seconds: life)
        hide = Task { [weak self] in
            try? await Task.sleep(for: .seconds(life))
            guard !Task.isCancelled else { return }
            self?.dismiss(animated: true)
        }
    }

    func dismiss(animated: Bool) {
        hide?.cancel()
        hide = nil
        guard let toast = shown else { return }
        shown = nil
        guard animated else {
            toast.removeFromSuperview()
            return
        }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.1
            context.timingFunction = Motion.in
            toast.animator().alphaValue = 0
            toast.animator().frame.origin.x += 8
        }, completionHandler: { toast.removeFromSuperview() })
    }

    @objc private func undoPressed(_: Any?) {
        let action = undo
        dismiss(animated: true)
        action?()
    }

    private static func runLifeBar(in toast: NSView, seconds: Double) {
        let bar = CALayer()
        bar.backgroundColor = NSColor(calibratedWhite: 1, alpha: 0.35).cgColor
        bar.anchorPoint = CGPoint(x: 0, y: 0)
        bar.frame = CGRect(x: 0, y: 0, width: toast.bounds.width, height: 2)
        toast.layer?.addSublayer(bar)
        let shrink = CABasicAnimation(keyPath: "bounds.size.width")
        shrink.fromValue = toast.bounds.width
        shrink.toValue = 0
        shrink.duration = seconds
        shrink.fillMode = .forwards
        shrink.isRemovedOnCompletion = false
        bar.add(shrink, forKey: "life")
    }

    private static func make(_ message: String, button title: String?, target: ToastPresenter)
        -> NSView
    {
        let label = NSTextField(labelWithString: message)
        label.font = .systemFont(ofSize: 12.5)
        label.textColor = .white
        label.sizeToFit()
        var width = label.frame.width + 28
        let view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor(calibratedWhite: 0.14, alpha: 0.97).cgColor
        view.layer?.borderColor = NSColor(calibratedWhite: 1, alpha: 0.12).cgColor
        view.layer?.borderWidth = 1
        view.layer?.cornerRadius = 9
        view.layer?.masksToBounds = true
        label.frame.origin = NSPoint(x: 14, y: 10)
        view.addSubview(label)
        if let title {
            let button = NSButton(title: title, target: target, action: #selector(undoPressed(_:)))
            button.bezelStyle = .inline
            button.font = .systemFont(ofSize: 11.5, weight: .semibold)
            button.sizeToFit()
            button.frame.origin = NSPoint(x: width - 6, y: 7)
            view.addSubview(button)
            width += button.frame.width + 6
        }
        view.frame = NSRect(x: 0, y: 0, width: width, height: label.frame.height + 20)
        return view
    }
}
