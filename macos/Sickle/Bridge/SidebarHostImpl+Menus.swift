import Foundation

extension SidebarHostImpl {
    func tabMenu(id: String, top: Double) {
        context.overlay.openMenu(in: window, kind: "tab", id: id, rowTop: top)
    }

    func folderMenu(id: String, top: Double) {
        context.overlay.openMenu(in: window, kind: "folder", id: id, rowTop: top)
    }

    func splitMenu(id: String, top: Double) {
        context.overlay.openMenu(in: window, kind: "split", id: id, rowTop: top)
    }

    func beginRename(id: String) { window.focusRename(id) }
}
