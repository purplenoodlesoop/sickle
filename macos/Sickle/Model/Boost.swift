import Foundation

nonisolated struct BoostID: Identifier {
    let rawValue: String
}

nonisolated enum BoostScheme: String, Codable, CaseIterable, Sendable {
    case auto
    case dark
    case light
}

nonisolated struct Boost: Hashable, Codable, Sendable {
    var id: BoostID
    var name: String
    var patterns: [String]
    var enabled: Bool
    var colorScheme: BoostScheme
    var font: String?
    var zaps: [String]
    var allowScriptsOnSensitive: Bool

    init(id: BoostID = .fresh(), name: String, patterns: [String]) {
        self.id = id
        self.name = name
        self.patterns = patterns
        enabled = true
        colorScheme = .auto
        font = nil
        zaps = []
        allowScriptsOnSensitive = false
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(BoostID.self, forKey: .id)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? "Boost"
        patterns = try container.decodeIfPresent([String].self, forKey: .patterns) ?? []
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        colorScheme = try container.decodeIfPresent(BoostScheme.self, forKey: .colorScheme) ?? .auto
        font = try container.decodeIfPresent(String.self, forKey: .font)
        zaps = try container.decodeIfPresent([String].self, forKey: .zaps) ?? []
        allowScriptsOnSensitive = try container.decodeIfPresent(
            Bool.self,
            forKey: .allowScriptsOnSensitive
        )
            ?? false
    }

    func matches(_ url: URL) -> Bool {
        enabled && patterns.contains { Glob.matches($0, url.absoluteString) }
    }

    static func patternForSite(_ url: URL) -> String {
        guard let host = url.host() else { return url.absoluteString }
        return "*://\(host)/*"
    }
}

nonisolated struct BoostFiles: Hashable, Sendable {
    var manifest: Boost
    var css: String
    var script: String

    var isEmpty: Bool {
        css.isEmpty && script.isEmpty && manifest.zaps.isEmpty && manifest.font == nil
            && manifest.colorScheme == .auto
    }

    var generatedCSS: String {
        var parts: [String] = []
        if !manifest.zaps.isEmpty {
            parts.append(manifest.zaps.joined(separator: ", ") + " { display: none !important; }")
        }
        if let font = manifest.font, !font.isEmpty {
            parts.append("*, *::before, *::after { font-family: \"\(font)\" !important; }")
        }
        switch manifest.colorScheme {
        case .dark:
            parts.append(
                ":root { color-scheme: dark; filter: invert(1) hue-rotate(180deg);"
                    + " background: #fff; }"
            )
            parts.append(
                "img, video, canvas, picture, [style*=\"background-image\"]"
                    + " { filter: invert(1) hue-rotate(180deg); }"
            )
        case .light:
            parts.append(":root { color-scheme: light; }")
        case .auto:
            break
        }
        parts.append(css)
        return parts.filter { !$0.isEmpty }.joined(separator: "\n")
    }
}

nonisolated enum Glob {
    static func matches(_ pattern: String, _ text: String) -> Bool {
        guard let regex = try? NSRegularExpression(
            pattern: regexSource(pattern),
            options: [.caseInsensitive]
        ) else {
            return false
        }
        let text = withPath(text)
        return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    static func withPath(_ text: String) -> String {
        guard let separator = text.range(of: "://") else { return text }
        let rest = text[separator.upperBound...]
        guard !rest.contains("/") else { return text }
        let stop = rest.firstIndex { $0 == "?" || $0 == "#" } ?? rest.endIndex
        return String(text[..<stop]) + "/" + String(text[stop...])
    }

    private static let anyScheme = "[a-z][a-z0-9+.-]*"
    private static let hostCharacter = "[^/?#]"

    static func regexSource(_ pattern: String) -> String {
        let trimmed = pattern.trimmingCharacters(in: .whitespaces)
        guard trimmed != "*", !trimmed.isEmpty else { return "^.*$" }
        let scheme: String
        let rest: Substring
        if let separator = trimmed.range(of: "://") {
            let given = trimmed[..<separator.lowerBound]
            scheme = given == "*" ? anyScheme : escaped(given, wildcard: "[^:/]*")
            rest = trimmed[separator.upperBound...]
        } else {
            scheme = anyScheme
            rest = Substring(trimmed)
        }
        let slash = rest.firstIndex(of: "/") ?? rest.endIndex
        let host = rest[..<slash]
        let path = rest[slash...]
        let hostSource: String = if host == "*" {
            "\(hostCharacter)*"
        } else if host.hasPrefix("*.") {
            "(?:\(hostCharacter)*\\.)?" + escaped(host.dropFirst(2), wildcard: "\(hostCharacter)*")
        } else {
            escaped(host, wildcard: "\(hostCharacter)*")
        }
        let pathSource = path.isEmpty ? "(?:[/?#].*)?" : escaped(path, wildcard: ".*")
        return "^" + scheme + "://" + hostSource + pathSource + "$"
    }

    private static func escaped(_ part: Substring, wildcard: String) -> String {
        part.split(separator: "*", omittingEmptySubsequences: false)
            .map { NSRegularExpression.escapedPattern(for: String($0)) }
            .joined(separator: wildcard)
    }
}
