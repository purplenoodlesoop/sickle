import AppKit

extension BrowserWindowController {
    static let growthWait = 0.18

    func growPage(_ id: TabID) {
        growing = id
        page.hideForGrowth()
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.growthWait) { [weak self] in
            guard let self, growing == id else { return }
            let bounds = page.view.bounds
            grow(from: NSRect(x: -sidebarFrame.width / 2, y: bounds.midY, width: 1, height: 1))
        }
    }

    func selectionShown(top: Double, height: Double) {
        guard let growing, space?.selected == growing else { return }
        let bounds = page.view.bounds
        let width = sidebarFrame.width
        grow(from: NSRect(
            x: -width + 8, y: bounds.height - top - height, width: width - 16, height: height
        ))
    }

    private func grow(from rect: NSRect) {
        growing = nil
        page.grow(from: rect)
    }
}
