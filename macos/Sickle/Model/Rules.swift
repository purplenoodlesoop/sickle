import Foundation

nonisolated struct RuleID: Identifier {
    let rawValue: String
}

nonisolated struct RuleMatch: Hashable, Codable, Sendable {
    var domain: String?
    var pattern: String?
    var sourceApp: String?

    func matches(_ url: URL, sourceApp app: String?) -> Bool {
        var conditions = 0
        if let domain, !domain.isEmpty {
            conditions += 1
            guard let host = url.host()?.lowercased(),
                  Self.host(host, isUnder: domain.lowercased())
            else {
                return false
            }
        }
        if let pattern, !pattern.isEmpty {
            conditions += 1
            guard Glob.matches(pattern, url.absoluteString) else { return false }
        }
        if let sourceApp, !sourceApp.isEmpty {
            conditions += 1
            guard let app,
                  app.caseInsensitiveCompare(sourceApp) == .orderedSame else { return false }
        }
        return conditions > 0
    }

    private static func host(_ host: String, isUnder domain: String) -> Bool {
        host == domain || host.hasSuffix("." + domain)
    }
}

nonisolated struct RuleTarget: Hashable, Codable, Sendable {
    var space: SpaceID
    var folder: FolderID?
    var tier: Tier
    var littleWindow: Bool
}

nonisolated struct Rule: Hashable, Codable, Sendable {
    var id: RuleID
    var match: RuleMatch
    var target: RuleTarget

    init(id: RuleID = .fresh(), match: RuleMatch, target: RuleTarget) {
        self.id = id
        self.match = match
        self.target = target
    }
}

nonisolated extension [Rule] {
    func route(_ url: URL, sourceApp: String?) -> Rule? {
        first { $0.match.matches(url, sourceApp: sourceApp) }
    }

    func saving(_ rule: Rule) -> [Rule] {
        if let index = firstIndex(where: { $0.id == rule.id }) {
            var next = self
            next[index] = rule
            return next
        }
        return self + [rule]
    }

    func moving(_ id: RuleID, to index: Int) -> [Rule] {
        guard let from = firstIndex(where: { $0.id == id }) else { return self }
        var next = self
        let rule = next.remove(at: from)
        next.insert(rule, at: Swift.min(Swift.max(index, 0), next.count))
        return next
    }
}

nonisolated enum RulesAction: Sendable {
    case save(Rule)
    case delete(RuleID)
    case move(RuleID, to: Int)
}
