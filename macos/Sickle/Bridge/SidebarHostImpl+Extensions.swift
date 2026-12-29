import AppKit
import UniformTypeIdentifiers

extension SidebarHostImpl {
    func extensionAction(id: String, x: Double, y: Double, width: Double, height: Double) {
        guard let view = window.sidebarController?.view,
              let extensionContext = context.extensions.context(id) else { return }
        let rect = NSRect(x: x, y: view.bounds.height - y - height, width: width, height: height)
        context.extensionHost.anchor = (view, rect)
        let tab = window.selectedTab.flatMap { context.registry.host($0.id) }
        extensionContext.performAction(for: tab)
    }

    func installExtension(link: String) async throws -> String? {
        await context.extensions.install(link: link)
    }

    func installExtensionFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [
            .zip,
            .folder,
            UTType(filenameExtension: "crx"),
            UTType(filenameExtension: "xpi"),
        ].compactMap(\.self)
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let extensions = context.extensions
        Task { [weak window] in
            if let failure = await extensions.install(file: url) {
                window?.showToast(failure, undo: nil)
            }
        }
    }

    func setExtensionEnabled(id: String, enabled: Bool) {
        context.extensions.setEnabled(id, enabled)
    }

    func removeExtension(id: String) {
        context.extensions.remove(id)
    }

    func toggleExtensionOnSite(id: String) {
        guard let selected = window.selectedTab,
              let host = context.registry.host(selected.id)?.webView.url?.host(),
              let name = context.extensions.record(id)?.name,
              let on = context.extensions.toggleSite(id, host: host) else { return }
        let site = host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        for page in context.registry.hosts.values {
            guard let other = page.webView.url?.host(),
                  other == site || other.hasSuffix("." + site) else { continue }
            page.webView.reload()
        }
        window.toasts.show("\(name) is \(on ? "on" : "off") on \(site).", undo: nil)
    }

    func openExtensionOptions(id: String) {
        guard let url = context.extensions.context(id)?.optionsPageURL else { return }
        context.open(url, in: space)
    }

    func checkExtensionUpdates() async throws -> String {
        await context.extensions.checkUpdates()
    }
}
