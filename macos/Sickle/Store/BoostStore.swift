import Foundation

final class BoostStore {
    private(set) var boosts: [BoostFiles] = []
    var changed: () -> Void = {}
    private let directory: URL
    private var watcher: DispatchSourceFileSystemObject?
    private var descriptor: Int32 = -1
    private var reloadTask: Task<Void, Never>?

    init(profile: Profile) {
        directory = profile.directory.appending(path: "boosts", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        reload()
        watch()
    }

    func matching(_ url: URL) -> [BoostFiles] {
        boosts.filter { $0.manifest.matches(url) }
    }

    func boost(_ id: BoostID) -> BoostFiles? {
        boosts.first { $0.manifest.id == id }
    }

    func save(_ files: BoostFiles) {
        let folder = directory.appending(
            path: files.manifest.id.rawValue,
            directoryHint: .isDirectory
        )
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? Profile.encoder.encode(files.manifest) {
            try? data.write(to: folder.appending(path: "manifest.json"), options: .atomic)
        }
        try? files.css.write(
            to: folder.appending(path: "style.css"),
            atomically: true,
            encoding: .utf8
        )
        try? files.script.write(
            to: folder.appending(path: "script.js"),
            atomically: true,
            encoding: .utf8
        )
        reload()
    }

    func delete(_ id: BoostID) {
        try? FileManager.default.removeItem(at: directory.appending(path: id.rawValue))
        reload()
    }

    func forSite(_ url: URL, creating: Bool) -> BoostFiles? {
        if let existing = boosts.first(where: { $0.manifest.matches(url) }) { return existing }
        guard creating, let host = url.host() else { return nil }
        let created = BoostFiles(
            manifest: Boost(name: host, patterns: [Boost.patternForSite(url)]), css: "", script: ""
        )
        save(created)
        return boost(created.manifest.id)
    }

    func export(_ id: BoostID) -> Data? {
        guard let files = boost(id) else { return nil }
        let bundle = BoostBundle(manifest: files.manifest, css: files.css, script: files.script)
        return try? Profile.encoder.encode(bundle)
    }

    func importBundle(_ data: Data) -> Bool {
        guard let bundle = try? Profile.decoder.decode(BoostBundle.self, from: data)
        else { return false }
        var manifest = bundle.manifest
        manifest.id = .fresh()
        save(BoostFiles(manifest: manifest, css: bundle.css, script: bundle.script))
        return true
    }

    func reload() {
        let folders = (try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: nil
        )) ?? []
        boosts = folders.compactMap { folder in
            guard let data = try? Data(contentsOf: folder.appending(path: "manifest.json")),
                  let manifest = try? Profile.decoder.decode(Boost.self, from: data)
            else { return nil }
            let css = (try? String(
                contentsOf: folder.appending(path: "style.css"),
                encoding: .utf8
            )) ?? ""
            let script = (try? String(
                contentsOf: folder.appending(path: "script.js"),
                encoding: .utf8
            )) ?? ""
            return BoostFiles(manifest: manifest, css: css, script: script)
        }
        .sorted {
            $0.manifest.name.localizedCaseInsensitiveCompare($1.manifest.name) == .orderedAscending
        }
        changed()
    }

    private func watch() {
        descriptor = open(directory.path, O_EVTONLY)
        guard descriptor >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: [.write, .rename, .delete, .attrib], queue: .main
        )
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.scheduleReload() }
        }
        source.resume()
        watcher = source
    }

    private func scheduleReload() {
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            self?.reload()
        }
    }
}

nonisolated struct BoostBundle: Codable {
    var manifest: Boost
    var css: String
    var script: String
}
