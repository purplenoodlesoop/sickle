import AppKit

extension AppContext {
    func wireRefresh() {
        downloads.changed = { [weak self] in self?.refreshWindows() }
        icons.changed = { [weak self] in self?.refreshWindows() }
        registry.changed = { [weak self] in self?.refreshWindows() }
        registry.iconFound = { [weak self] host, urls in self?.iconFound(urls, for: host.id) }
    }

    func wireLinkHover() {
        registry.linkHovered = { [weak self] host, url in
            self?.windows.controllers.first { $0.page.current.contains(host.webView) }?
                .page.showLink(url)
        }
    }

    func wirePictureInPicture() {
        registry.popupWindow = { [weak self] configuration in
            self?.windows.openLittle(popup: configuration, sourceApp: nil, topLeft: nil)
        }
        pictureInPicture.park = { [weak self] host, settled in
            guard let self else { return }
            let space = store.state.space(containing: host.id)
            let controller = space.flatMap { windows.controller(for: $0.id) } ?? windows.standard
            controller?.page.park(host.webView, settled: settled)
        }
        registry.released = { [weak self] host in self?.pictureInPicture.released(host.id) }
        registry.progressReported = { [weak self] host, state in
            self?.pictureInPicture.progressed(host, state)
        }
        pictureInPicture.backToTab = { [weak self] host in
            guard let self else { return }
            NSApp.activate()
            registry.activate(host.id)
            let home = store.state.space(containing: host.id)
                .flatMap { windows.controller(for: $0.id) }
            (home ?? windows.standard)?.window?.makeKeyAndOrderFront(nil)
        }
    }
}
