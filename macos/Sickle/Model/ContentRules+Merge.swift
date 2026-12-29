import Foundation

nonisolated struct ConvertedRules: Sendable {
    var blocks: [ContentRule]
    var cosmetic: [ContentRule]
    var exceptions: [ContentRule]

    var all: [ContentRule] { blocks + cosmetic + exceptions }
}

nonisolated extension ContentRules {
    static func convert(_ texts: [String]) -> ConvertedRules {
        var blocks: [ContentRule] = []
        var exceptions: [ContentRule] = []
        var cosmetic: [ContentRule] = []
        var exempt: [String: [String]] = [:]
        for text in texts {
            for raw in text.split(whereSeparator: \.isNewline) {
                let line = raw.trimmingCharacters(in: .whitespaces)
                guard !line.isEmpty, !line.hasPrefix("!"), !line.hasPrefix("[") else { continue }
                if let (selector, domains) = cosmeticException(line) {
                    exempt[selector, default: []] += domains
                } else if let hide = cosmeticRule(line) {
                    cosmetic.append(hide)
                } else if line.hasPrefix("@@") {
                    networkRule(String(line.dropFirst(2)), action: "ignore-previous-rules")
                        .map { exceptions.append($0) }
                } else {
                    networkRule(line, action: "block").map { blocks.append($0) }
                }
            }
        }
        return ConvertedRules(
            blocks: blocks,
            cosmetic: cosmetic.compactMap { exempting($0, from: exempt) },
            exceptions: exceptions
        )
    }

    static func networkChunks(_ rules: ConvertedRules) -> [[ContentRule]] {
        let exceptions = Array(rules.exceptions.prefix(maximumPerList / 2))
        let room = maximumPerList - exceptions.count
        guard !rules.blocks.isEmpty else { return exceptions.isEmpty ? [] : [exceptions] }
        return stride(from: 0, to: rules.blocks.count, by: room).map {
            Array(rules.blocks[$0 ..< min($0 + room, rules.blocks.count)]) + exceptions
        }
    }

    static func cosmeticChunks(_ rules: ConvertedRules) -> [[ContentRule]] {
        chunked(rules.cosmetic)
    }
}
