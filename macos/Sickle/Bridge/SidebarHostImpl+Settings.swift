import AppKit
import Foundation
import UniformTypeIdentifiers

extension SidebarHostImpl {
    func rules() -> [RuleView] {
        store.state.rules.map { rule in
            RuleView(
                id: rule.id.rawValue,
                domain: rule.match.domain,
                pattern: rule.match.pattern,
                sourceApp: rule.match.sourceApp,
                spaceId: rule.target.space.rawValue,
                tier: rule.target.tier.rawValue,
                folderId: rule.target.folder?.rawValue,
                littleWindow: rule.target.littleWindow
            )
        }
    }

    func saveRule(rule: RuleView) {
        let saved = Rule(
            id: RuleID(rawValue: rule.id.isEmpty ? RuleID.fresh().rawValue : rule.id),
            match: RuleMatch(domain: rule.domain, pattern: rule.pattern, sourceApp: rule.sourceApp),
            target: RuleTarget(
                space: SpaceID(rawValue: rule.spaceId),
                folder: rule.folderId.map(FolderID.init(rawValue:)),
                tier: Tier(rawValue: rule.tier) ?? .today,
                littleWindow: rule.littleWindow
            )
        )
        store.dispatch(.rules(.save(saved)))
    }

    func deleteRule(id: String) { store.dispatch(.rules(.delete(RuleID(rawValue: id)))) }
    func moveRule(id: String, index: Int64) { store.dispatch(.rules(.move(
        RuleID(rawValue: id),
        to: Int(index)
    ))) }

    func setPeek(scope: String) {
        PeekScope(rawValue: scope).map { store.dispatch(.space(.setPeek(space, $0))) }
    }

    func setExternalLinks(target: String) {
        ExternalLinkTarget(rawValue: target).map { store.dispatch(.settings(.externalLinks($0))) }
    }

    func setRulesWithinSpace(enabled: Bool) { store.dispatch(.settings(.rulesWithinSpace(enabled)))
    }

    func mediaAction(tabId: String, action: String) {
        context.registry.host(TabID(rawValue: tabId))?.control(action)
    }

    func setAutoplay(tabId: String, allowed: Bool) {
        let id = TabID(rawValue: tabId)
        guard let host = store.state.tab(id)?.url.host() else { return }
        store.dispatch(.settings(.autoplay(host: host, allowed: allowed)))
    }

    func setPictureInPicture(tabId: String, enabled: Bool) {
        guard let host = store.state.tab(TabID(rawValue: tabId))?.url.host() else { return }
        store.dispatch(.settings(.pictureInPicture(host: host, enabled: enabled)))
    }

    func resetTheme() {
        store.dispatch(.space(.setTheme(space, nil)))
    }

    func setTheme(theme edit: ThemeEdit) {
        let theme = SpaceTheme(
            base: edit.base,
            gradient: edit.gradient,
            intensity: edit.intensity,
            tint: edit.tint,
            vibrance: edit.vibrance,
            contrast: edit.contrast,
            grain: edit.grain,
            appearance: ThemeAppearance(rawValue: edit.appearance) ?? .dark
        )
        store.dispatch(.space(.setTheme(space, theme)))
    }

    func exportTheme() {
        guard let theme = store.state.space(space)?.theme else { return }
        let panel = NSSavePanel()
        panel
            .nameFieldStringValue = "\(store.state.space(space)?.name ?? "Space").sickle-theme.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url,
              let data = try? Profile.encoder.encode(theme) else { return }
        try? data.write(to: url)
    }

    func importTheme() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url, let data = try? Data(contentsOf: url),
              let theme = try? Profile.decoder.decode(SpaceTheme.self, from: data) else { return }
        store.dispatch(.space(.setTheme(space, theme)))
    }

    func setBlocking(tabId: String, enabled: Bool) {
        let id = TabID(rawValue: tabId)
        guard let host = store.state.tab(id)?.url.host() else { return }
        store.dispatch(.settings(.blocking(host: host, enabled: enabled)))
    }

    func sitePermissions() -> [PermissionView] {
        store.state.settings.sites.capture
            .sorted { ($0.host, $0.kind.title) < ($1.host, $1.kind.title) }
            .map { PermissionView(
                host: $0.host, kind: $0.kind.rawValue, title: $0.kind.title, granted: $0.granted
            ) }
    }

    func setSitePermission(host: String, kind: String, granted: Bool) {
        guard let kind = CaptureKind(rawValue: kind) else { return }
        store.dispatch(.settings(.capture(host: host, kind: kind, granted: granted)))
    }

    func forgetSitePermission(host: String, kind: String) {
        guard let kind = CaptureKind(rawValue: kind) else { return }
        store.dispatch(.settings(.forgetCapture(host: host, kind: kind)))
    }

    func setBlockingPaused(paused: Bool) {
        store.dispatch(.settings(.blockingPaused(paused)))
    }

    func customRules() -> String { context.filters.customRules }

    func setCustomRules(text: String) { context.filters.customRules = text }

    func refreshFilters() {
        Task { await context.filters.refreshNow() }
    }

    func translatePage(tabId: String) { context.translate(TabID(rawValue: tabId)) }

    func showOriginal(tabId: String) {
        context.registry.host(TabID(rawValue: tabId))?.showOriginal()
    }
}
