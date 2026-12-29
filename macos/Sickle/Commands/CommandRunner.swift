import AppKit

struct CommandRunner {
    let window: BrowserWindowController

    private var context: AppContext { window.context }
    private var store: AppStore { context.store }
    private var selected: Tab? { window.selectedTab }
    private var selectedItem: TabID? { window.space?.selected }
    private var host: TabHost? { selected.flatMap { context.registry.host($0.id) } }
    private var webView: WKWebView? { host?.webView }
    private var isPrivate: Bool { window.space?.isPrivate ?? false }

    func perform(_ command: Command) {
        switch command {
        case .commandBar: window.focusCommandBar(query: webView?.url?.absoluteString)
        case .newTab: window.focusCommandBar()
        case .closeTab: closeSelected()
        case .reopenClosed: reopenClosed()
        case .nextTab: stepTab(by: 1)
        case .previousTab: stepTab(by: -1)
        case .archiveTab: selected.map { store.dispatch(.archive(.archive($0.id, at: Date()))) }
        case .reload: webView?.reload()
        case .back: webView?.goBack()
        case .forward: webView?.goForward()
        case .toggleSidebar: window.toggleSidebar()
        case .pinTab: selected.map { store.dispatch(.tab(.togglePin($0.id))) }
        case .favoriteTab: toggleFavorite()
        case .renameTab: selected.map { window.focusRename($0.id.rawValue) }
        case .copyLink: copy(format: "url")
        case .copyLinkMarkdown: copy(format: "markdown")
        case .resetHome: selected.map { store.dispatch(.tab(.resetHome($0.id))) }
        case .nextSpace: if !isPrivate { step(by: 1) }
        case .previousSpace: if !isPrivate { step(by: -1) }
        case .space1, .space2, .space3, .space4, .space5, .space6, .space7, .space8, .space9:
            if !isPrivate { command.spaceNumber.map { jump(to: $0 - 1) } }
        case .newSpace: if !isPrivate { newSpace() }
        case .toggleArchive: window.toggleArchive()
        case .settings: window.toggleSettings()
        case .boosts: window.toggleBoosts()
        case .translate: selected.map { context.translate($0.id) }
        case .showOriginal: selected.map { context.registry.host($0.id)?.showOriginal() }
        case .newFolder: newFolder()
        case .zoomIn, .zoomOut, .zoomReset, .findInPage, .printPage, .hardReload,
             .findNext, .findPrevious, .findSelection,
             .clearSiteData, .clearAllData, .openFile, .makeDefaultBrowser:
            performOnPage(command)
        case .duplicateTab: selected.map { context.duplicate($0.id, in: window.spaceID) }
        case .openLittle: context.windows.openLittle(nil, sourceApp: nil)
        case .favorite1, .favorite2, .favorite3, .favorite4, .favorite5, .favorite6, .favorite7,
             .favorite8, .favorite9:
            if !isPrivate { command.favoriteNumber.map { selectFavorite($0 - 1) } }
        }
    }

    private func performOnPage(_ command: Command) {
        switch command {
        case .hardReload: webView?.reloadFromOrigin()
        case .zoomIn: host.map { $0.setZoom($0.webView.pageZoom + 0.1) }
        case .zoomOut: host.map { $0.setZoom($0.webView.pageZoom - 0.1) }
        case .zoomReset: host?.setZoom(1)
        case .findInPage: window.showFind()
        case .findNext: window.findAgain(backwards: false)
        case .findPrevious: window.findAgain(backwards: true)
        case .findSelection: window.findSelection()
        case .printPage: webView.map(Printing.print)
        case .clearSiteData: selected.map { context.clearSiteData(of: $0.id, in: window.window) }
        case .clearAllData: context.clearAllWebsiteData(in: window.window)
        case .openFile:
            LocalFiles.shared.pick(in: window.window) { url in
                grow(context.open(url, in: window.spaceID))
            }
        case .makeDefaultBrowser: DefaultBrowser.claim()
        default: break
        }
    }

    nonisolated static func pageURL(of id: String) -> URL? {
        let parts = id.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }
        switch parts[0] {
        case "url": return URL(string: parts[1])
        case "search": return URLGuess.search(parts[1])
        default: return nil
        }
    }

    private func grow(_ opened: TabID?) {
        opened.map(window.growPage)
    }

    func run(result id: String, query: String) {
        let parts = id.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return }
        switch parts[0] {
        case "url": URL(string: parts[1]).map { grow(context.open($0, in: window.spaceID)) }
        case "search": grow(context.open(URLGuess.search(parts[1]), in: window.spaceID))
        case "tab": focus(TabID(rawValue: parts[1]))
        case "space": context.windows.show(SpaceID(rawValue: parts[1]), in: window)
        case "action": Command(rawValue: parts[1]).map(perform)
        case "archived": store.dispatch(.archive(.restore(TabID(rawValue: parts[1]), at: Date())))
        default: break
        }
    }

    private func focus(_ id: TabID) {
        context.windows.focus(id, from: window)
    }

    private func copy(format: String) {
        guard let selected else { return }
        Clipboard.copy([selected], format: format)
        window.showToast("Link copied", undo: nil)
    }

    private func reopenClosed() {
        guard let last = store.state.archive.last(where: { $0.space == window.spaceID })
        else { return }
        store.dispatch(.archive(.restore(last.tab.id, at: Date())))
    }

    private func closeSelected() {
        guard let item = selectedItem else {
            window.window?.performClose(nil)
            return
        }
        store.dispatch(.tab(.close(item, at: Date(), live: context.registry.liveIDs)))
    }

    private func toggleFavorite() {
        guard !isPrivate, let selected else { return }
        store.dispatch(.tab(.toggleFavorite(selected.id, into: window.spaceID)))
    }

    private func stepTab(by step: Int) {
        guard let space = window.space else { return }
        let order = store.state.selectionOrder(in: space)
        guard let next = order.stepped(from: space.selected, by: step) else { return }
        store.dispatch(.tab(.select(next, at: Date())))
    }

    private func selectFavorite(_ index: Int) {
        let favorites = store.state.favorites
        guard favorites.indices.contains(index) else { return }
        store.dispatch(.tab(.select(favorites[index].id, at: Date())))
    }

    private func step(by offset: Int) {
        let spaces = store.state.liveSpaces.map(\.id)
        guard let index = spaces.firstIndex(of: window.spaceID), !spaces.isEmpty else { return }
        let next = (index + offset + spaces.count) % spaces.count
        context.windows.show(spaces[next], in: window)
    }

    private func jump(to index: Int) {
        let spaces = store.state.liveSpaces.map(\.id)
        guard spaces.indices.contains(index) else { return }
        context.windows.show(spaces[index], in: window)
    }

    private func newSpace() {
        let space = Space(name: "Space \(store.state.spaces.count + 1)")
        Task {
            await store.send(.space(.create(space)))
            context.windows.show(space.id, in: window)
        }
    }

    private func newFolder() {
        let folder = Folder(name: "New folder")
        store.dispatch(.folder(.create(
            folder,
            in: window.spaceID,
            at: Placement(slot: .root, index: .max)
        )))
    }
}

import WebKit
