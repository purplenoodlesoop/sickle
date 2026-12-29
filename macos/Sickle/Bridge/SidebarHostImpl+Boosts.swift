import AppKit
import Foundation
import UniformTypeIdentifiers

extension SidebarHostImpl {
    func boosts() -> [BoostView] {
        let current = window.selectedTab?.url
        return context.boosts.boosts.map { files in
            BoostView(
                id: files.manifest.id.rawValue,
                name: files.manifest.name,
                patterns: files.manifest.patterns,
                enabled: files.manifest.enabled,
                colorScheme: files.manifest.colorScheme.rawValue,
                font: files.manifest.font,
                zaps: files.manifest.zaps,
                allowScriptsOnSensitive: files.manifest.allowScriptsOnSensitive,
                css: files.css,
                script: files.script,
                matchesCurrent: current.map { files.manifest.matches($0) } ?? false
            )
        }
    }

    func newBoostForCurrentSite() -> BoostView? {
        guard let url = window.selectedTab?.url,
              context.boosts.forSite(url, creating: true) != nil else { return nil }
        return boosts().first { $0.matchesCurrent }
    }

    func saveBoost(boost: BoostView) {
        var manifest = Boost(
            id: BoostID(rawValue: boost.id.isEmpty ? BoostID.fresh().rawValue : boost.id),
            name: boost.name,
            patterns: boost.patterns.map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
        )
        manifest.enabled = boost.enabled
        manifest.colorScheme = BoostScheme(rawValue: boost.colorScheme) ?? .auto
        manifest.font = boost.font.flatMap { $0.isEmpty ? nil : $0 }
        manifest.zaps = boost.zaps
        manifest.allowScriptsOnSensitive = boost.allowScriptsOnSensitive
        context.boosts.save(BoostFiles(manifest: manifest, css: boost.css, script: boost.script))
    }

    func deleteBoost(id: String) {
        context.boosts.delete(BoostID(rawValue: id))
    }

    func startZapPicker() {
        guard let tab = window.selectedTab else { return }
        context.registry.host(tab.id)?.startZapPicker()
    }

    func exportBoost(id: String) {
        guard let data = context.boosts.export(BoostID(rawValue: id)),
              let name = context.boosts.boost(BoostID(rawValue: id))?.manifest.name else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(name).sickle-boost.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? data.write(to: url)
    }

    func importBoost(url: String) async -> Bool {
        guard let source = URL(string: url) else { return false }
        if source.isFileURL {
            guard let data = try? Data(contentsOf: source) else { return false }
            return context.boosts.importBundle(data)
        }
        guard let (data, _) = try? await URLSession.shared.data(from: source) else { return false }
        return context.boosts.importBundle(data)
    }
}
