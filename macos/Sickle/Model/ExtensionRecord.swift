import Foundation

nonisolated struct RuntimeAnswer: Hashable, Codable, Sendable {
    enum Kind: String, Codable, Sendable {
        case permission
        case pattern
        case url
    }

    var kind: Kind
    var value: String
    var granted: Bool
}

nonisolated struct GrantSet: Hashable, Codable, Sendable {
    var permissions: [String]
    var patterns: [String]

    static let empty = GrantSet(permissions: [], patterns: [])

    var isEmpty: Bool { permissions.isEmpty && patterns.isEmpty }

    func subtracting(_ other: GrantSet) -> GrantSet {
        GrantSet(
            permissions: permissions.filter { !other.permissions.contains($0) },
            patterns: patterns.filter { !other.patterns.contains($0) }
        )
    }

    func union(_ other: GrantSet) -> GrantSet {
        GrantSet(
            permissions: permissions + other.subtracting(self).permissions,
            patterns: patterns + other.subtracting(self).patterns
        )
    }
}

nonisolated struct ExtensionRecord: Hashable, Codable, Sendable {
    var id: String
    var storeID: String?
    var name: String
    var version: String
    var enabled: Bool
    var installedAt: Date
    var answers: [RuntimeAnswer] = []
    var granted: GrantSet?
    var declinedVersion: String?
    var workerPath: String?

    init(
        id: String, storeID: String?, name: String, version: String,
        enabled: Bool, installedAt: Date, answers: [RuntimeAnswer] = [], granted: GrantSet? = nil
    ) {
        self.id = id
        self.storeID = storeID
        self.name = name
        self.version = version
        self.enabled = enabled
        self.installedAt = installedAt
        self.answers = answers
        self.granted = granted
        declinedVersion = nil
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        storeID = try values.decodeIfPresent(String.self, forKey: .storeID)
        name = try values.decode(String.self, forKey: .name)
        version = try values.decode(String.self, forKey: .version)
        enabled = try values.decode(Bool.self, forKey: .enabled)
        installedAt = try values.decode(Date.self, forKey: .installedAt)
        answers = try values.decodeIfPresent([RuntimeAnswer].self, forKey: .answers) ?? []
        granted = try values.decodeIfPresent(GrantSet.self, forKey: .granted)
        declinedVersion = try values.decodeIfPresent(String.self, forKey: .declinedVersion)
        workerPath = try values.decodeIfPresent(String.self, forKey: .workerPath)
    }

    mutating func remember(_ answer: RuntimeAnswer) {
        answers.removeAll { $0.kind == answer.kind && $0.value == answer.value }
        answers.append(answer)
    }

    static func freshID() -> String {
        UUID().uuidString.lowercased().replacingOccurrences(of: "-", with: "")
    }
}

nonisolated struct ExtensionLedger: Codable, Sendable {
    var controller: UUID
    var extensions: [ExtensionRecord]

    static func fresh() -> ExtensionLedger {
        ExtensionLedger(controller: UUID(), extensions: [])
    }
}

nonisolated struct ExtensionOffer: Hashable, Sendable {
    var name: String
    var version: String
    var lines: [String]
    var verb = "Install"
}

nonisolated enum StoreLink {
    static let chromeVersion = "140.0.0.0"
    static let hosts: Set<String> = ["chromewebstore.google.com", "chrome.google.com"]
    static let packageHosts = ["google.com", "googleusercontent.com", "gvt1.com"]
    private static let endpoint = "https://clients2.google.com/service/update2/crx"

    static func isPackageSource(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", let host = url.host()?.lowercased()
        else { return false }
        return packageHosts.contains { host == $0 || host.hasSuffix("." + $0) }
    }

    static func id(from text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if isID(trimmed) { return trimmed }
        guard let url = URL(string: trimmed), let host = url.host()?.lowercased(),
              hosts.contains(host)
        else { return nil }
        return url.pathComponents.last(where: isID)
    }

    static func isID(_ text: String) -> Bool {
        text.count == 32 && text.allSatisfy { ("a" ... "p").contains($0) }
    }

    static func download(_ id: String) -> URL? {
        URL(
            string: "\(endpoint)?response=redirect&prodversion=\(chromeVersion)"
                + "&acceptformat=crx3&x=id%3D\(id)%26uc"
        )
    }

    static func updateCheck(_ id: String, version: String) -> URL? {
        URL(
            string: "\(endpoint)?prodversion=\(chromeVersion)"
                + "&acceptformat=crx3&x=id%3D\(id)%26v%3D\(version)%26uc"
        )
    }
}

nonisolated struct UpdateReply: Equatable, Sendable {
    let version: String
    let codebase: URL

    static func parse(_ xml: String) -> UpdateReply? {
        guard let open = xml.range(of: "<updatecheck"),
              let close = xml[open.upperBound...].firstIndex(of: ">")
        else { return nil }
        let tag = String(xml[open.lowerBound ... close])
        guard let version = attribute("version", in: tag),
              let codebase = attribute("codebase", in: tag).flatMap(URL.init(string:)),
              StoreLink.isPackageSource(codebase)
        else { return nil }
        return UpdateReply(version: version, codebase: codebase)
    }

    private static func attribute(_ name: String, in tag: String) -> String? {
        guard let range = tag.range(of: " \(name)=\"") else { return nil }
        let rest = tag[range.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return String(rest[..<end])
    }
}

nonisolated enum PermissionWording {
    static func describe(_ permission: String) -> String {
        switch permission {
        case "activeTab": "Act on the tab you are using when you click it"
        case "alarms": "Run on a schedule"
        case "clipboardWrite": "Write to the clipboard"
        case "contextMenus", "menus": "Add context menu items"
        case "cookies": "Read and change cookies on the sites it may access"
        case "declarativeNetRequest", "declarativeNetRequestWithHostAccess":
            "Block and change requests"
        case "declarativeNetRequestFeedback": "See which requests its rules matched"
        case "nativeMessaging": "Talk to other apps on this Mac"
        case "notifications": "Show notifications"
        case "scripting": "Run scripts on the sites it may access"
        case "storage", "unlimitedStorage": "Store data"
        case "tabs": "See the titles and addresses of all tabs"
        case "webNavigation": "See where tabs navigate"
        case "webRequest": "See requests on the sites it may access"
        default: permission
        }
    }

    static func describe(pattern: String) -> String {
        let everything = "Read and change every site you visit"
        guard pattern != "<all_urls>" else { return everything }
        var host = pattern
        if let range = host.range(of: "://") { host = String(host[range.upperBound...]) }
        if let slash = host.firstIndex(of: "/") { host = String(host[..<slash]) }
        if host.hasPrefix("*.") { host.removeFirst(2) }
        return host == "*" ? everything : "Read and change \(host)"
    }

    static func lines(permissions: [String], patterns: [String]) -> [String] {
        var seen: Set<String> = []
        return (permissions.map { describe($0) } + patterns.map { describe(pattern: $0) })
            .filter { seen.insert($0).inserted }
    }
}
