import Foundation

nonisolated enum Action: Sendable {
    case tab(TabAction)
    case folder(FolderAction)
    case archive(ArchiveAction)
    case space(SpaceAction)
    case history(HistoryAction)
    case settings(SettingsAction)
    case rules(RulesAction)
    case split(SplitAction)
}

nonisolated enum TabAction: Sendable {
    case open(Tab, in: SpaceID, select: Bool)
    case select(TabID, at: Date)
    case close(TabID, at: Date, live: Set<TabID> = [])
    case togglePin(TabID)
    case toggleFavorite(TabID, into: SpaceID)
    case remove(TabID)
    case navigated(TabID, url: URL, title: String)
    case titled(TabID, String)
    case scrolled(TabID, Double)
    case rename(TabID, String?)
    case setEmoji(TabID, String?)
    case icon(TabID, URL?)
    case pin(TabID)
    case unpin(TabID)
    case favorite(TabID)
    case reorderFavorite(TabID, to: Int)
    case unfavorite(TabID, into: SpaceID)
    case resetHome(TabID)
    case setHome(TabID)
    case move(TabID, in: SpaceID, to: Placement)
    case moveToToday(TabID, in: SpaceID, index: Int)
    case moveToSpace(TabID, SpaceID)
}

nonisolated enum FolderAction: Sendable {
    case create(Folder, in: SpaceID, at: Placement)
    case rename(FolderID, String)
    case toggle(FolderID)
    case delete(FolderID, at: Date)
    case move(FolderID, in: SpaceID, to: Placement)
}

nonisolated enum ArchiveAction: Sendable {
    case archive(TabID, at: Date)
    case restore(TabID, at: Date)
    case remove(TabID)
    case tick(
        at: Date, live: Set<TabID>, playing: Set<TabID>, holding: Set<TabID> = [],
        constrained: Bool = false, strain: Strain = Strain()
    )
}

nonisolated enum SpaceAction: Sendable {
    case create(Space)
    case rename(SpaceID, String)
    case setIcon(SpaceID, String)
    case reorder([SpaceID])
    case archive(SpaceID)
    case restore(SpaceID)
    case setArchiveInterval(SpaceID, ArchiveInterval)
    case setSidebarWidth(SpaceID, Double?)
    case setPeek(SpaceID, PeekScope)
    case setTheme(SpaceID, SpaceTheme?)
    case show(SpaceID)
    case hide(SpaceID)
    case activate(SpaceID)
    case replace(SpaceID, with: SpaceID)
    case remove(SpaceID)
}

nonisolated enum HistoryAction: Sendable {
    case visited(URL, title: String, at: Date)
    case clear
}

nonisolated enum SettingsAction: Sendable {
    case set(Settings)
    case bind(action: String, KeyCombo?)
    case externalLinks(ExternalLinkTarget)
    case rulesWithinSpace(Bool)
    case autoplay(host: String, allowed: Bool)
    case pictureInPicture(host: String, enabled: Bool)
    case blockingPaused(Bool)
    case blocking(host: String, enabled: Bool)
    case capture(host: String, kind: CaptureKind, granted: Bool)
    case forgetCapture(host: String, kind: CaptureKind)
    case appLink(host: String, scheme: String)
    case zoom(host: String, level: Double)
}
