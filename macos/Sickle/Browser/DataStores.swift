import WebKit

enum DataStores {
    static let shared: WKWebsiteDataStore = redirected() ?? .default()
    private(set) nonisolated(unsafe) static var generalStorage: URL?

    static func markInteracted(_ url: URL) {
        let selector = NSSelectorFromString("_logUserInteraction:completionHandler:")
        guard shared.responds(to: selector) else { return }
        let done: @convention(block) () -> Void = {}
        _ = shared.perform(selector, with: url, with: done as AnyObject)
    }

    private static func redirected() -> WKWebsiteDataStore? {
        guard let configurationClass = NSClassFromString("_WKWebsiteDataStoreConfiguration")
            as? NSObject.Type else { return nil }
        let configuration = configurationClass.init()
        let key = "fastServerTrustEvaluationEnabled"
        guard configuration.responds(to: NSSelectorFromString(key)) else { return nil }
        configuration.setValue(true, forKey: key)
        StoreMigration.redirect(configuration)
        generalStorage = configuration.value(forKey: "generalStorageDirectory") as? URL
        let initializer = NSSelectorFromString("_initWithConfiguration:")
        guard let allocated = (WKWebsiteDataStore.self as AnyObject)
            .perform(NSSelectorFromString("alloc"))?.takeUnretainedValue(),
            allocated.responds(to: initializer)
        else { return nil }
        return allocated.perform(initializer, with: configuration)?.takeUnretainedValue()
            as? WKWebsiteDataStore
    }
}

enum StoreMigration {
    struct Piece {
        var key: String
        var setter: String?
        var name: String
    }

    static let pieces = [
        Piece(key: "generalStorageDirectory", setter: nil, name: "Origins"),
        Piece(
            key: "_resourceLoadStatisticsDirectory", setter: "_setResourceLoadStatisticsDirectory:",
            name: "ResourceLoadStatistics"
        ),
        Piece(
            key: "_serviceWorkerRegistrationDirectory",
            setter: "_setServiceWorkerRegistrationDirectory:", name: "ServiceWorkers"
        ),
        Piece(
            key: "_cacheStorageDirectory",
            setter: "_setCacheStorageDirectory:",
            name: "CacheStorage"
        ),
    ]

    static var root: URL? {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first?
            .appending(path: "WebKit/Sickle", directoryHint: .isDirectory)
    }

    static func redirect(_ configuration: NSObject) {
        let files = FileManager.default
        guard let root else { return }
        for piece in pieces {
            let setter = piece.setter.map(NSSelectorFromString)
            guard configuration.responds(to: NSSelectorFromString(piece.key)),
                  setter.map(configuration.responds(to:)) ?? true else { continue }
            let target = root.appending(path: piece.name, directoryHint: .isDirectory)
            if !files.fileExists(atPath: target.path),
               let source = configuration.value(forKey: piece.key) as? URL,
               files.fileExists(atPath: source.path)
            {
                try? files.createDirectory(at: root, withIntermediateDirectories: true)
                try? files.copyItem(at: source, to: target)
            }
            if let setter {
                _ = configuration.perform(setter, with: target as NSURL)
            } else {
                configuration.setValue(target, forKey: piece.key)
            }
        }
    }
}
