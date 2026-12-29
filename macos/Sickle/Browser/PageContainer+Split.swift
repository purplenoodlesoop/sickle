import AppKit

extension PageContainer {
    func splitView(_ split: NSSplitView, resizeSubviewsWithOldSize _: NSSize) {
        distribute(split)
    }

    func splitView(
        _ split: NSSplitView,
        constrainSplitPosition proposed: CGFloat,
        ofSubviewAt _: Int
    ) -> CGFloat {
        guard split.subviews.count == 2 else { return proposed }
        let total = split.isVertical ? split.bounds.width : split.bounds.height
        let half = (total - split.dividerThickness) / 2
        let within = abs(proposed - half) < 8
        let key = ObjectIdentifier(split)
        if within, !snapped.contains(key) {
            snapped.insert(key)
            Haptics.snap()
        } else if !within {
            snapped.remove(key)
        }
        return within ? half : proposed
    }

    func splitView(_: NSSplitView, shouldAdjustSizeOfSubview _: NSView) -> Bool {
        true
    }

    func splitViewWillResizeSubviews(_ notification: Notification) {
        dragging = notification.userInfo?["NSSplitViewDividerIndex"] != nil
    }

    func splitViewDidResizeSubviews(_ notification: Notification) {
        guard let split = notification.object as? NSSplitView, dragging else { return }
        let total = split.subviews
            .reduce(0.0) { $0 + (split.isVertical ? $1.frame.width : $1.frame.height) }
        guard total > 0 else { return }
        shares[ObjectIdentifier(split)] = split.subviews.map {
            (split.isVertical ? $0.frame.width : $0.frame.height) / total
        }
        guard split.superview === view else { return }
        resizeTask?.cancel()
        resizeTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, let self else { return }
            guard let shares = shares[ObjectIdentifier(split)] else { return }
            fractionsChanged(Array(shares.dropLast()))
        }
    }
}
