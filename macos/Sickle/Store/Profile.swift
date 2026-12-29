import Foundation

nonisolated struct Profile {
    let directory: URL

    static func standard() -> Profile {
        let support = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]
        return Profile(directory: support.appending(path: "Sickle", directoryHint: .isDirectory))
    }

    var isEmpty: Bool {
        !FileManager.default.fileExists(atPath: file(.spaces).path)
    }

    func load() -> State {
        guard FileManager.default.fileExists(atPath: file(.spaces).path) else { return .initial() }
        return State(
            spaces: read(.spaces) ?? [],
            favorites: read(.favorites) ?? [],
            archive: read(.archive) ?? [],
            settings: read(.settings) ?? .standard,
            session: read(.session) ?? .empty,
            shortcuts: read(.shortcuts) ?? [:],
            rules: read(.rules) ?? [],
            history: read(.history) ?? []
        )
    }

    enum File: String {
        case spaces, favorites, archive, history, settings, session, shortcuts, rules
    }

    func file(_ file: File) -> URL {
        directory.appending(path: "\(file.rawValue).json")
    }

    private func read<Value: Decodable>(_ file: File) -> Value? {
        guard let data = try? Data(contentsOf: self.file(file)) else { return nil }
        return try? Self.decoder.decode(Value.self, from: data)
    }

    static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
