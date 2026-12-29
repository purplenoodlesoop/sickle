import Foundation

nonisolated struct ContentTrigger: Hashable, Codable, Sendable {
    var urlFilter: String
    var urlFilterIsCaseSensitive: Bool?
    var resourceType: [String]?
    var loadType: [String]?
    var ifDomain: [String]?
    var unlessDomain: [String]?

    enum CodingKeys: String, CodingKey {
        case urlFilter = "url-filter"
        case urlFilterIsCaseSensitive = "url-filter-is-case-sensitive"
        case resourceType = "resource-type"
        case loadType = "load-type"
        case ifDomain = "if-domain"
        case unlessDomain = "unless-domain"
    }
}

nonisolated struct ContentAction: Hashable, Codable, Sendable {
    var type: String
    var selector: String?
}

nonisolated struct ContentRule: Hashable, Codable, Sendable {
    var trigger: ContentTrigger
    var action: ContentAction
}

nonisolated enum ContentRules {
    static let maximumPerList = 150_000
    static let converterVersion = 6

    static func supported(_ regex: String) -> Bool {
        let banned = ["{", "}", "|", "\\d", "\\w", "\\s", "\\b", "\\B", "(?", "\\1", "\\2"]
        return !banned.contains { regex.contains($0) }
    }

    static func convert(_ text: String) -> [ContentRule] {
        convert([text]).all
    }

    static func cosmeticException(_ line: String) -> (String, [String])? {
        guard let range = line.range(of: "#@#") else { return nil }
        let selector = String(line[range.upperBound...])
        let domains = line[..<range.lowerBound].split(separator: ",")
            .filter { !$0.hasPrefix("~") }
            .map { "*" + $0 }
        guard !selector.isEmpty, !domains.isEmpty else { return nil }
        return (selector, domains)
    }

    static func exempting(
        _ rule: ContentRule,
        from exempt: [String: [String]]
    ) -> ContentRule? {
        guard let selector = rule.action.selector, let domains = exempt[selector] else {
            return rule
        }
        var next = rule
        if let included = rule.trigger.ifDomain {
            let kept = included.filter { entry in
                !domains.contains { $0 == entry || $0.hasSuffix("." + entry.dropFirst()) }
            }
            guard !kept.isEmpty else { return nil }
            next.trigger.ifDomain = kept
        } else {
            next.trigger.unlessDomain = Array(Set((rule.trigger.unlessDomain ?? []) + domains))
                .sorted()
        }
        return next
    }

    static func chunked(_ rules: [ContentRule]) -> [[ContentRule]] {
        stride(from: 0, to: rules.count, by: maximumPerList).map { Array(rules[$0 ..< min(
            $0 + maximumPerList,
            rules.count
        )]) }
    }

    static func json(_ rules: [ContentRule]) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        guard let data = try? encoder.encode(rules),
              let text = String(bytes: data, encoding: .utf8)
        else {
            return "[]"
        }
        return text
    }

    static func cosmeticRule(_ line: String) -> ContentRule? {
        guard let range = line.range(of: "##") else { return nil }
        let domains = line[..<range.lowerBound]
        let selector = String(line[range.upperBound...])
        guard !selector.isEmpty, !selector.contains(":-abp-"), !selector.contains(":has("),
              !selector.contains(":style("), !selector.contains(":matches-css"),
              !selector.contains(":xpath(")
        else { return nil }
        var trigger = ContentTrigger(urlFilter: ".*")
        if !domains.isEmpty {
            let parts = domains.split(separator: ",").map(String.init)
            let included = parts.filter { !$0.hasPrefix("~") }.map { "*" + $0 }
            let excluded = parts.filter { $0.hasPrefix("~") }.map { "*" + $0.dropFirst() }
            if !included.isEmpty { trigger.ifDomain = included }
            if !excluded.isEmpty { trigger.unlessDomain = excluded }
            guard trigger.ifDomain == nil || trigger.unlessDomain == nil else { return nil }
        }
        return ContentRule(
            trigger: trigger,
            action: .init(type: "css-display-none", selector: selector)
        )
    }

    static func networkRule(_ line: String, action: String) -> ContentRule? {
        guard !line.contains("#") else { return nil }
        let parts = line.split(separator: "$", maxSplits: 1, omittingEmptySubsequences: false)
        let pattern = String(parts[0])
        var trigger = ContentTrigger(urlFilter: "")
        if parts.count == 2 {
            guard applyOptions(String(parts[1]), to: &trigger) else { return nil }
        }
        guard let filter = urlFilter(from: pattern) else { return nil }
        trigger.urlFilter = filter
        return ContentRule(trigger: trigger, action: .init(type: action))
    }

    private static func applyOptions(_ options: String, to trigger: inout ContentTrigger) -> Bool {
        var types: [String] = []
        for option in options.split(separator: ",").map(String.init) {
            if let type = resourceType(option) {
                types.append(type)
            } else if option == "third-party" {
                trigger.loadType = ["third-party"]
            } else if option == "~third-party" || option == "first-party" {
                trigger.loadType = ["first-party"]
            } else if option.hasPrefix("domain=") {
                guard applyDomains(String(option.dropFirst(7)), to: &trigger) else { return false }
            } else if !option.hasPrefix("~") {
                return false
            }
        }
        if !types.isEmpty { trigger.resourceType = types }
        return true
    }

    private static func resourceType(_ option: String) -> String? {
        switch option {
        case "script": "script"
        case "image": "image"
        case "stylesheet": "style-sheet"
        case "font": "font"
        case "media": "media"
        case "xmlhttprequest", "xhr": "fetch"
        case "subdocument": "document"
        case "ping": "ping"
        case "websocket": "websocket"
        case "other": "raw"
        default: nil
        }
    }

    private static func applyDomains(_ list: String, to trigger: inout ContentTrigger) -> Bool {
        let domains = list.split(separator: "|").map(String.init)
        let included = domains.filter { !$0.hasPrefix("~") }.map { "*" + $0 }
        let excluded = domains.filter { $0.hasPrefix("~") }.map { "*" + $0.dropFirst() }
        if !included.isEmpty { trigger.ifDomain = included }
        if !excluded.isEmpty { trigger.unlessDomain = excluded }
        return trigger.ifDomain == nil || trigger.unlessDomain == nil
    }

    static func urlFilter(from pattern: String) -> String? {
        if pattern.hasPrefix("/"), pattern.hasSuffix("/"), pattern.count > 2 {
            let regex = String(pattern.dropFirst().dropLast())
            return supported(regex) ? regex : nil
        }
        var filter = pattern
        var prefix = ""
        var suffix = ""
        if filter.hasPrefix("||") {
            prefix = "^[^:]+://+([^:/]+\\.)?"
            filter.removeFirst(2)
        } else if filter.hasPrefix("|") {
            prefix = "^"
            filter.removeFirst()
        }
        if filter.hasSuffix("|") {
            suffix = "$"
            filter.removeLast()
        }
        guard !filter.isEmpty else { return nil }
        var escaped = ""
        for character in filter {
            switch character {
            case "*": escaped += ".*"
            case "^": escaped += "[^a-zA-Z0-9_.%-]"
            case ".", "+", "?", "$", "{", "}", "(", ")", "[", "]", "|", "\\",
                 "/": escaped += "\\" + String(character)
            default: escaped.append(character)
            }
        }
        return prefix + escaped + suffix
    }
}
