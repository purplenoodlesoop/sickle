import Foundation

nonisolated struct SessionStore {
    static let limit = 64 * 1024 * 1024
    let directory: URL

    struct Saved {
        let url: URL
        let state: Data
        let scroll: Double?
    }

    private let queue = DispatchQueue(label: "app.sickle.sessions", qos: .utility)

    init(profile: Profile) {
        directory = profile.directory.appending(path: "sessions", directoryHint: .isDirectory)
    }

    func save(_ id: TabID, url: URL, state: Data, scroll: Double) {
        let file = file(id)
        queue.async {
            let files = FileManager.default
            try? files.createDirectory(at: directory, withIntermediateDirectories: true)
            let envelope: [String: Any] = [
                "url": url.absoluteString, "state": state, "scroll": scroll,
            ]
            guard let data = try? PropertyListSerialization.data(
                fromPropertyList: envelope, format: .binary, options: 0
            ) else { return }
            try? data.write(to: file, options: .atomic)
            trim()
        }
    }

    func load(_ id: TabID) -> Saved? {
        guard let data = try? Data(contentsOf: file(id)),
              let envelope = try? PropertyListSerialization.propertyList(
                  from: data, options: [], format: nil
              ) as? [String: Any],
              let text = envelope["url"] as? String, let url = URL(string: text),
              let state = envelope["state"] as? Data
        else { return nil }
        return Saved(url: url, state: state, scroll: envelope["scroll"] as? Double)
    }

    /// Returns once everything saved so far is on the disk.
    func settle() {
        queue.sync {}
    }

    func forget(_ id: TabID) {
        let file = file(id)
        queue.async { try? FileManager.default.removeItem(at: file) }
    }

    func prune(keeping ids: Set<TabID>) {
        queue.async {
            for file in entries() where !ids.contains(TabID(
                rawValue: file.deletingPathExtension()
                    .lastPathComponent
            )) {
                try? FileManager.default.removeItem(at: file)
            }
        }
    }

    private struct Entry {
        let file: URL
        let size: Int
        let modified: Date
    }

    private func trim() {
        var entries = entries().compactMap { file -> Entry? in
            let values = try? file.resourceValues(forKeys: [
                .fileSizeKey,
                .contentModificationDateKey,
            ])
            guard let size = values?.fileSize else { return nil }
            return Entry(
                file: file,
                size: size,
                modified: values?.contentModificationDate ?? .distantPast
            )
        }
        entries.sort { $0.modified > $1.modified }
        var total = 0
        for entry in entries {
            total += entry.size
            if total > Self.limit { try? FileManager.default.removeItem(at: entry.file) }
        }
    }

    private func entries() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey]
        )) ?? []
    }

    private func file(_ id: TabID) -> URL {
        directory.appending(path: "\(id.rawValue).plist")
    }
}
