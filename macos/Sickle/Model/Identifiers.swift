import Foundation

nonisolated protocol Identifier: RawRepresentable, Hashable, Codable,
    Sendable where RawValue == String
{
    init(rawValue: String)
}

nonisolated extension Identifier {
    static func fresh() -> Self { Self(rawValue: UUID().uuidString.lowercased()) }
}

nonisolated struct TabID: Identifier {
    let rawValue: String
}

nonisolated struct FolderID: Identifier {
    let rawValue: String
}

nonisolated struct SpaceID: Identifier {
    let rawValue: String
}

nonisolated struct DownloadID: Identifier {
    let rawValue: String
}
