import Foundation

nonisolated struct ArchivedTab: Hashable, Codable, Sendable {
    var tab: Tab
    var space: SpaceID
    var archivedAt: Date
}

nonisolated struct HistoryEntry: Hashable, Codable, Sendable {
    var url: URL
    var title: String
    var visitedAt: Date
    var visits: Int
}

nonisolated enum ExternalLinkTarget: String, Codable, Sendable {
    case littleWindow
    case mainWindow
}

nonisolated struct Settings: Hashable, Codable, Sendable {
    var archiveRetentionDays: Int
    var discardPinnedAfter: TimeInterval
    var discardTodayAfter: TimeInterval
    var sidebarWidth: Double
    var historyLimit: Int
    var externalLinks: ExternalLinkTarget
    var rulesWithinSpace: Bool
    var autoplayAllowed: [String]
    var pictureInPictureOff: [String]
    var blockingPaused: Bool
    var blockingOff: [String]
    var sites: SiteAnswers

    static let standard = Settings(
        archiveRetentionDays: 90,
        discardPinnedAfter: 12 * 3600,
        discardTodayAfter: 2 * 3600,
        sidebarWidth: 260,
        historyLimit: 20000,
        externalLinks: .littleWindow,
        rulesWithinSpace: false,
        autoplayAllowed: [],
        pictureInPictureOff: [],
        blockingPaused: false,
        blockingOff: [],
        sites: .none
    )

    init(
        archiveRetentionDays: Int,
        discardPinnedAfter: TimeInterval,
        discardTodayAfter: TimeInterval,
        sidebarWidth: Double,
        historyLimit: Int,
        externalLinks: ExternalLinkTarget,
        rulesWithinSpace: Bool,
        autoplayAllowed: [String],
        pictureInPictureOff: [String],
        blockingPaused: Bool,
        blockingOff: [String],
        sites: SiteAnswers = .none
    ) {
        self.archiveRetentionDays = archiveRetentionDays
        self.discardPinnedAfter = discardPinnedAfter
        self.discardTodayAfter = discardTodayAfter
        self.sidebarWidth = sidebarWidth
        self.historyLimit = historyLimit
        self.externalLinks = externalLinks
        self.rulesWithinSpace = rulesWithinSpace
        self.autoplayAllowed = autoplayAllowed
        self.pictureInPictureOff = pictureInPictureOff
        self.blockingPaused = blockingPaused
        self.blockingOff = blockingOff
        self.sites = sites
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let standard = Settings.standard
        archiveRetentionDays = try container.decodeIfPresent(
            Int.self,
            forKey: .archiveRetentionDays
        )
            ?? standard.archiveRetentionDays
        discardPinnedAfter = try container.decodeIfPresent(
            TimeInterval.self,
            forKey: .discardPinnedAfter
        )
            ?? standard.discardPinnedAfter
        discardTodayAfter = try container.decodeIfPresent(
            TimeInterval.self,
            forKey: .discardTodayAfter
        )
            ?? standard.discardTodayAfter
        sidebarWidth = try container.decodeIfPresent(Double.self, forKey: .sidebarWidth) ?? standard
            .sidebarWidth
        historyLimit = try container.decodeIfPresent(Int.self, forKey: .historyLimit) ?? standard
            .historyLimit
        externalLinks = try container.decodeIfPresent(
            ExternalLinkTarget.self,
            forKey: .externalLinks
        )
            ?? standard.externalLinks
        rulesWithinSpace = try container.decodeIfPresent(Bool.self, forKey: .rulesWithinSpace)
            ?? standard.rulesWithinSpace
        autoplayAllowed = try container
            .decodeIfPresent([String].self, forKey: .autoplayAllowed) ?? []
        pictureInPictureOff = try container.decodeIfPresent(
            [String].self,
            forKey: .pictureInPictureOff
        ) ?? []
        blockingPaused = try container.decodeIfPresent(Bool.self, forKey: .blockingPaused) ?? false
        blockingOff = try container.decodeIfPresent([String].self, forKey: .blockingOff) ?? []
        sites = try container.decodeIfPresent(SiteAnswers.self, forKey: .sites) ?? .none
    }

    func pausingBlocking(_ paused: Bool) -> Settings {
        var next = self
        next.blockingPaused = paused
        return next
    }

    func blocking(_ host: String, enabled: Bool) -> Settings {
        var next = self
        next.blockingOff = Self.toggled(blockingOff, host, !enabled)
        return next
    }

    func blocks(_ url: URL) -> Bool {
        !blockingPaused && !blockingOff.contains(url.host() ?? "")
    }

    func allowingAutoplay(_ host: String, _ allowed: Bool) -> Settings {
        var next = self
        next.autoplayAllowed = Self.toggled(autoplayAllowed, host, allowed)
        return next
    }

    func pictureInPicture(_ host: String, enabled: Bool) -> Settings {
        var next = self
        next.pictureInPictureOff = Self.toggled(pictureInPictureOff, host, !enabled)
        return next
    }

    private static func toggled(_ hosts: [String], _ host: String, _ present: Bool) -> [String] {
        let without = hosts.filter { $0 != host }
        return present ? without + [host] : without
    }

    func withExternalLinks(_ target: ExternalLinkTarget) -> Settings {
        var next = self
        next.externalLinks = target
        return next
    }

    func withRulesWithinSpace(_ enabled: Bool) -> Settings {
        var next = self
        next.rulesWithinSpace = enabled
        return next
    }

    func withSites(_ sites: SiteAnswers) -> Settings {
        var next = self
        next.sites = sites
        return next
    }
}

nonisolated struct Session: Hashable, Codable, Sendable {
    var openSpaces: [SpaceID]
    var activeSpace: SpaceID?

    static let empty = Session(openSpaces: [], activeSpace: nil)
}

nonisolated struct KeyCombo: Hashable, Codable, Sendable {
    var key: String
    var command: Bool
    var option: Bool
    var shift: Bool
    var control: Bool

    init(
        _ key: String,
        command: Bool = false,
        option: Bool = false,
        shift: Bool = false,
        control: Bool = false
    ) {
        self.key = key
        self.command = command
        self.option = option
        self.shift = shift
        self.control = control
    }
}
