import AppKit

extension PageContainer {
    static let growthStart = 0.25
    static let growthDuration = 0.18

    func hideForGrowth() {
        view.alphaValue = 0
    }

    func grow(from rect: NSRect) {
        let size = view.bounds.size
        guard size.width > 0, size.height > 0 else {
            view.alphaValue = 1
            return
        }
        view.layer?.add(
            Motion.scaling(
                from: Self.growthStart, to: 1, over: Self.growthDuration, in: size,
                anchor: CGPoint(x: rect.midX / size.width, y: rect.midY / size.height)
            ),
            forKey: "grow"
        )
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.growthDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            view.animator().alphaValue = 1
        }
    }
}
