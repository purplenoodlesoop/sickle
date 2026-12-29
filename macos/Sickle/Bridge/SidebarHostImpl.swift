import AppKit
import FlutterMacOS
import WebKit

final class SidebarHostImpl: SidebarHost {
    unowned let window: BrowserWindowController

    init(window: BrowserWindowController) {
        self.window = window
    }

    var context: AppContext { window.context }
    var store: AppStore { context.store }
    private var runner: CommandRunner { CommandRunner(window: window) }
    var space: SpaceID { window.spaceID }

    func selectTab(id: String) {
        context.overlay.hidePreview()
        context.windows.focus(TabID(rawValue: id), from: window)
    }

    func hoverTab(id: String?, top: Double) {
        window.hover(tab: id.map(TabID.init(rawValue:)), rowTop: top)
    }

    func selectionShown(top: Double, height: Double) {
        window.selectionShown(top: top, height: height)
    }

    func goBack() { window.page.focusedWebView?.goBack() }
    func goForward() { window.page.focusedWebView?.goForward() }
    func reload() { window.page.focusedWebView?.reload() }
    func dragWindow() {
        if context.overlay.standalone {
            context.overlay.dragPanel()
        } else {
            window.dragWindow()
        }
    }

    func openCommandBar(query: String?) { window.focusCommandBar(query: query) }
    func overlayDone(generation: Int64) { context.overlay.done(generation: generation) }
    func panelShown(shown: Bool, wide: Bool) {
        window.panelOpen = shown
        window.widenSidebar(wide)
    }

    func openUrl(url: String, select: Bool) {
        let target = URLGuess.url(from: url) ?? URLGuess.search(url)
        if let little = context.overlay.attachedLittle {
            little.load(target)
            return
        }
        if context.overlay.standalone {
            let topLeft = context.overlay.standaloneTopLeft
            context.overlay.standaloneConsumed()
            context.windows.openLittle(target, sourceApp: nil, topLeft: topLeft)
            return
        }
        context.open(target, in: space, select: select)
    }

    func closeTab(id: String) {
        store.dispatch(.tab(.close(
            TabID(rawValue: id),
            at: Date(),
            live: context.registry.liveIDs
        )))
    }

    func resetHome(id: String) { store.dispatch(.tab(.resetHome(TabID(rawValue: id)))) }

    func setHome(id: String) { store.dispatch(.tab(.setHome(TabID(rawValue: id)))) }

    func moveTab(id: String, tier: TierKind, folderId: String?, index: Int64) {
        Haptics.drop()
        let tab = TabID(rawValue: id)
        switch tier {
        case .favorites:
            store.dispatch(.tab(.favorite(tab)))
            store.dispatch(.tab(.reorderFavorite(tab, to: Int(index))))
        case .today: store.dispatch(.tab(.moveToToday(tab, in: space, index: Int(index))))
        case .pinned:
            let slot: Slot = folderId.map { .folder(FolderID(rawValue: $0)) } ?? .root
            store.dispatch(.tab(.move(
                tab,
                in: space,
                to: Placement(slot: slot, index: Int(index))
            )))
        }
    }

    func moveTabToSpace(id: String, spaceId: String) {
        Haptics.drop()
        store.dispatch(.tab(.moveToSpace(TabID(rawValue: id), SpaceID(rawValue: spaceId))))
    }

    func createFolder(name: String, parentFolderId: String?, index: Int64) {
        let slot: Slot = parentFolderId.map { .folder(FolderID(rawValue: $0)) } ?? .root
        store.dispatch(.folder(.create(
            Folder(name: name),
            in: space,
            at: Placement(slot: slot, index: Int(index))
        )))
    }

    func renameFolder(id: String, name: String) { store.dispatch(.folder(.rename(
        FolderID(rawValue: id),
        name
    ))) }
    func toggleFolder(id: String) { store.dispatch(.folder(.toggle(FolderID(rawValue: id)))) }
    func deleteFolder(id: String) { store.dispatch(.folder(.delete(
        FolderID(rawValue: id),
        at: Date()
    ))) }

    func moveFolder(id: String, parentFolderId: String?, index: Int64) {
        Haptics.drop()
        let slot: Slot = parentFolderId.map { .folder(FolderID(rawValue: $0)) } ?? .root
        store.dispatch(.folder(.move(
            FolderID(rawValue: id),
            in: space,
            to: Placement(slot: slot, index: Int(index))
        )))
    }

    func setArchiveAfter(interval: String) {
        ArchiveInterval(rawValue: interval).map { store.dispatch(.space(.setArchiveInterval(
            space,
            $0
        ))) }
    }

    func setSidebarWidth(width: Double) { store.dispatch(.space(.setSidebarWidth(space, width))) }
    func restoreArchived(id: String) { store.dispatch(.archive(.restore(
        TabID(rawValue: id),
        at: Date()
    ))) }
    func removeArchived(id: String) { store.dispatch(.archive(.remove(TabID(rawValue: id)))) }

    func trace(label: String) { Trace.mark("dart: " + label) }

    func run(resultId: String, query: String) {
        Trace.mark("run \(resultId.prefix(12))")
        if let url = CommandRunner.pageURL(of: resultId) {
            if let little = context.overlay.attachedLittle {
                little.load(url)
                return
            }
            if context.overlay.standalone {
                let topLeft = context.overlay.standaloneTopLeft
                context.overlay.standaloneConsumed()
                context.windows.openLittle(url, sourceApp: nil, topLeft: topLeft)
                return
            }
        } else if context.overlay.standalone {
            context.overlay.standaloneConsumed()
            window.showWindow(nil)
            window.window?.makeKeyAndOrderFront(nil)
        }
        runner.run(result: resultId, query: query)
    }

    func preview(tabId: String) async -> FlutterStandardTypedData? {
        guard let webView = context.registry.host(TabID(rawValue: tabId))?.webView
        else { return nil }
        let configuration = WKSnapshotConfiguration()
        configuration.snapshotWidth = 320
        guard let image = try? await webView.takeSnapshot(configuration: configuration),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else { return nil }
        nonisolated(unsafe) let bitmap = cgImage
        let png = await Task.detached { PNG.encode(bitmap) }.value
        return png.map(FlutterStandardTypedData.init(bytes:))
    }

    func copyTabs(tabIds: [String], format: String) {
        Clipboard.copy(tabIds.compactMap { store.state.tab(TabID(rawValue: $0)) }, format: format)
        window.showToast(tabIds.count == 1 ? "Link copied" : "Links copied", undo: nil)
    }

    func copyFolder(folderId: String, format: String) {
        guard let (_, folder) = store.state.folder(FolderID(rawValue: folderId)) else { return }
        Clipboard.copy(folder.tabs, format: format)
        window.showToast("Links copied", undo: nil)
    }

    func downloadAction(id: String, action: String) {
        context.downloads.perform(action, on: DownloadID(rawValue: id))
    }

    func shortcuts() -> [ShortcutView] {
        (context.shortcuts?.views ?? []) + context.extensions.shortcutViews
    }

    func bindShortcut(
        action: String,
        key: String?,
        command: Bool,
        option: Bool,
        shift: Bool,
        control: Bool
    ) {
        let combo = key.map { KeyCombo(
            $0,
            command: command,
            option: option,
            shift: shift,
            control: control
        ) }
        store.dispatch(.settings(.bind(action: action, combo)))
        context.extensions.bind(action, to: combo)
    }
}
