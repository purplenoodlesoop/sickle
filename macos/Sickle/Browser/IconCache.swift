import AppKit
import CryptoKit

final class IconCache {
    let directory: URL
    var changed: () -> Void = {}
    private var present: Set<String> = []
    private var inFlight: [URL: Task<Bool, Never>] = [:]
    private let session: URLSession

    init(profile: Profile) {
        directory = profile.directory.appending(path: "icons", directoryHint: .isDirectory)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.timeoutIntervalForRequest = 15
        session = URLSession(configuration: configuration)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let names = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        present = Set(names.filter { $0.hasSuffix(".png") }.map { String($0.dropLast(4)) })
    }

    nonisolated static func key(_ url: URL) -> String {
        SHA256.hash(data: Data(url.absoluteString.utf8))
            .prefix(16)
            .map { String(format: "%02x", $0) }
            .joined()
    }

    func path(_ url: URL) -> String? {
        let key = Self.key(url)
        guard present.contains(key) else { return nil }
        return directory.appending(path: "\(key).png").path
    }

    func warm(_ urls: [URL]) {
        for url in Set(urls) where path(url) == nil {
            Task { _ = await ensure(url) }
        }
    }

    func ensure(_ url: URL) async -> Bool {
        if path(url) != nil { return true }
        if let running = inFlight[url] { return await running.value }
        let task = Task<Bool, Never> { await fetch(url) }
        inFlight[url] = task
        let ok = await task.value
        inFlight[url] = nil
        return ok
    }

    private func fetch(_ url: URL) async -> Bool {
        guard let (data, response) = try? await session.data(from: url),
              (response as? HTTPURLResponse).map({ (200 ..< 300).contains($0.statusCode) }) ?? true,
              let png = IconRaster.png(from: data)
        else { return false }
        let key = Self.key(url)
        guard (try? png.write(to: directory.appending(path: "\(key).png"))) != nil
        else { return false }
        present.insert(key)
        changed()
        return true
    }
}

nonisolated enum IconRaster {
    static let side = 64.0

    static func png(from data: Data) -> Data? {
        guard let image = NSImage(data: data), image.isValid else { return nil }
        let size = NSSize(width: side, height: side)
        let drawn = NSImage(size: size, flipped: false) { rect in
            image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
            return true
        }
        guard let tiff = drawn.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff)
        else { return nil }
        return bitmap.representation(using: .png, properties: [:])
    }
}
