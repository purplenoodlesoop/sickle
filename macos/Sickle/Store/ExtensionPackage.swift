import Foundation

nonisolated enum ExtensionPackage {
    enum Failure: LocalizedError {
        case notAPackage
        case unpackFailed(String)
        case noManifest
        case notInStore
        case download(Int)
        case notAStoreLink
        case alreadyInstalled
        case cancelled

        var errorDescription: String? {
            switch self {
            case .notAPackage: "That file is not a signed extension package"
            case let .unpackFailed(detail): "Could not unpack the extension: \(detail)"
            case .noManifest: "The package has no manifest.json"
            case .notInStore: "The store has no extension with that id"
            case let .download(status): "The store answered \(status)"
            case .notAStoreLink: "Not a Chrome Web Store link"
            case .alreadyInstalled: "Already installed"
            case .cancelled: "Cancelled"
            }
        }
    }

    static func unpack(_ data: Data, into directory: URL, expecting id: String?) throws {
        guard let zip = CRX.zip(in: data, expecting: id) else { throw Failure.notAPackage }
        let files = FileManager.default
        try? files.removeItem(at: directory)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let archive = directory.deletingLastPathComponent().appending(path: "package.zip")
        try zip.write(to: archive)
        defer { try? files.removeItem(at: archive) }
        try extract(archive, into: directory)
        try flatten(directory)
        guard files.fileExists(atPath: directory.appending(path: "manifest.json").path) else {
            throw Failure.noManifest
        }
    }

    private static func extract(_ archive: URL, into directory: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-x", "-k", archive.path, directory.path]
        let errors = Pipe()
        process.standardError = errors
        process.standardOutput = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            let detail = String(
                data: errors.fileHandleForReading.readDataToEndOfFile(),
                encoding: .utf8
            ) ?? ""
            throw Failure.unpackFailed(detail.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private static func flatten(_ directory: URL) throws {
        let files = FileManager.default
        guard !files.fileExists(atPath: directory.appending(path: "manifest.json").path)
        else { return }
        let entries = try files.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.isDirectoryKey]
        ).filter { !$0.lastPathComponent.hasPrefix(".") && $0.lastPathComponent != "__MACOSX" }
        guard entries.count == 1, let only = entries.first,
              (try? only.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
        else { return }
        for item in try files.contentsOfDirectory(at: only, includingPropertiesForKeys: nil) {
            try files.moveItem(at: item, to: directory.appending(path: item.lastPathComponent))
        }
        try files.removeItem(at: only)
    }

    static func copy(folder: URL, into directory: URL) throws {
        let files = FileManager.default
        try? files.removeItem(at: directory)
        try files.createDirectory(
            at: directory.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try files.copyItem(at: folder, to: directory)
        guard files.fileExists(atPath: directory.appending(path: "manifest.json").path) else {
            throw Failure.noManifest
        }
    }
}
