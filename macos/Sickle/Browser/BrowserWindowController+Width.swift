import AppKit

extension BrowserWindowController {
    static let widenDuration = 0.22

    func widenSidebar(_ wide: Bool) {
        guard let content = window?.contentView else { return }
        let stored = space?.sidebarWidth ?? context.store.state.settings.sidebarWidth
        let third = (Double(content.frame.width) / 3).rounded()
        let target = wide ? max(stored, third) : stored
        animateSidebar(to: target)
    }

    private func animateSidebar(to target: Double) {
        sidebarAnimation?.invalidate()
        let start = sidebarWidth
        guard abs(start - target) > 0.5 else { return }
        let began = Date()
        let step: (Timer) -> Void = { [weak self] timer in
            guard let self else { return timer.invalidate() }
            let t = min(1, Date().timeIntervalSince(began) / Self.widenDuration)
            let eased = 1 - pow(1 - t, 3)
            split.splitView.setPosition(start + (target - start) * eased, ofDividerAt: 0)
            if t >= 1 {
                timer.invalidate()
                sidebarAnimation = nil
            }
        }
        sidebarAnimation = Timer.scheduledTimer(
            withTimeInterval: 1 / 120,
            repeats: true,
            block: step
        )
    }

    var sidebarWidth: Double {
        Double(split.splitView.arrangedSubviews.first?.frame.width ?? 0)
    }
}
