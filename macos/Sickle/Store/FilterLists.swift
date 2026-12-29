import Foundation
import WebKit

final class FilterLists {
    static let sources: [(name: String, url: URL)] = [
        ("easylist", "https://easylist.to/easylist/easylist.txt"),
        ("easyprivacy", "https://easylist.to/easylist/easyprivacy.txt"),
    ].compactMap { name, text in URL(string: text).map { (name: name, url: $0) } }

    private(set) var compiled: [WKContentRuleList] = []
    private(set) var problems: [String] = []
    var changed: () -> Void = {}
    private let directory: URL
    private var refreshTask: Task<Void, Never>?
    private var identifiers: [String] = []

    init(profile: Profile) {
        directory = profile.directory.appending(path: "filters", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    var customRules: String {
        get {
            (try? String(contentsOf: directory.appending(path: "custom.txt"), encoding: .utf8)) ??
                ""
        }
        set {
            try? newValue.write(
                to: directory.appending(path: "custom.txt"),
                atomically: true,
                encoding: .utf8
            )
            Task { await compile() }
        }
    }

    func start() {
        refreshTask = Task { [weak self] in
            await self?.compile()
            while !Task.isCancelled {
                await self?.refreshIfStale()
                try? await Task.sleep(for: .seconds(3600))
            }
        }
    }

    func refreshNow() async {
        for source in Self.sources {
            await download(source)
        }
        await compile()
    }

    private func refreshIfStale() async {
        var downloaded = false
        for source in Self.sources {
            let file = directory.appending(path: "\(source.name).txt")
            let modified = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate
            if let modified, Date().timeIntervalSince(modified) < 24 * 3600 { continue }
            await download(source)
            downloaded = true
        }
        if downloaded { await compile() }
    }

    private func download(_ source: (name: String, url: URL)) async {
        guard let (data, response) = try? await URLSession.shared.data(from: source.url),
              (response as? HTTPURLResponse)?.statusCode == 200, data.count > 1000
        else { return }
        try? data.write(to: directory.appending(path: "\(source.name).txt"), options: .atomic)
    }

    private func compile() async {
        let directory = directory
        let names = Self.sources.map(\.name) + ["custom"]
        let source = await Task.detached { FilterSource.read(names, in: directory) }.value
        let store = WKContentRuleListStore.default()
        var lists: [WKContentRuleList] = []
        var failures: [String] = []
        if let cached = await cachedLists(for: source, in: store) {
            lists = cached
        } else {
            let converted = await Task.detached { ContentRules.convert(source.texts) }.value
            let kinds = [
                ("net", ContentRules.networkChunks(converted)),
                ("css", ContentRules.cosmeticChunks(converted)),
            ]
            var counts: [Int] = []
            for (kind, chunks) in kinds {
                let made = await compile(chunks, kind: kind, of: source, in: store)
                lists += made.lists
                failures += made.problems
                counts.append(made.lists.count)
            }
            if failures.isEmpty {
                try? "\(source.digest) \(counts.map(String.init).joined(separator: " "))"
                    .write(to: marker, atomically: true, encoding: .utf8)
            }
        }
        compiled = lists
        problems = failures
        let ids = lists.compactMap(\.identifier)
        guard ids != identifiers else { return }
        identifiers = ids
        changed()
    }

    private var marker: URL { directory.appending(path: "filters.chunks") }

    private func compile(
        _ chunks: [[ContentRule]],
        kind: String,
        of source: FilterSource,
        in store: WKContentRuleListStore?
    ) async -> (lists: [WKContentRuleList], problems: [String]) {
        var lists: [WKContentRuleList] = []
        var problems: [String] = []
        for (index, chunk) in chunks.enumerated() {
            let json = await Task.detached { ContentRules.json(chunk) }.value
            do {
                if let list = try await store?.compileContentRuleList(
                    forIdentifier: source.identifier(kind, index), encodedContentRuleList: json
                ) {
                    lists.append(list)
                }
            } catch {
                problems.append("\(kind) rules \(index + 1): \(error.localizedDescription)")
            }
        }
        return (lists, problems)
    }

    private func cachedLists(
        for source: FilterSource,
        in store: WKContentRuleListStore?
    ) async -> [WKContentRuleList]? {
        guard let note = try? String(contentsOf: marker, encoding: .utf8) else { return nil }
        let parts = note.split(separator: " ")
        guard parts.count == 3, parts[0] == source.digest,
              let network = Int(parts[1]), let cosmetic = Int(parts[2])
        else { return nil }
        var lists: [WKContentRuleList] = []
        for (kind, count) in [("net", network), ("css", cosmetic)] {
            for index in 0 ..< count {
                guard let list = try? await store?
                    .contentRuleList(forIdentifier: source.identifier(kind, index))
                else { return nil }
                lists.append(list)
            }
        }
        return lists
    }
}

nonisolated struct FilterSource: Sendable {
    let texts: [String]
    let digest: String

    static func read(_ names: [String], in directory: URL) -> FilterSource {
        let texts = names.compactMap { name -> String? in
            let file = directory.appending(path: "\(name).txt")
            guard let text = try? String(contentsOf: file, encoding: .utf8), !text.isEmpty
            else { return nil }
            return text
        }
        return FilterSource(texts: texts, digest: digest(texts.joined(separator: "\n")))
    }

    func identifier(_ kind: String, _ index: Int) -> String {
        "sickle.v\(ContentRules.converterVersion).\(kind).\(index).\(digest)"
    }

    static func digest(_ text: String) -> String {
        var hash: UInt64 = 1_469_598_103_934_665_603
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1_099_511_628_211
        }
        return String(hash, radix: 16)
    }
}
