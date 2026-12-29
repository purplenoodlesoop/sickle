import AppKit
import WebKit

final class ExtensionStore {
    let controller: WKWebExtensionController
    private(set) var ledger: ExtensionLedger
    private(set) var contexts: [String: WKWebExtensionContext] = [:]
    private(set) var loadErrors: [String: String] = [:]
    var changed: () -> Void = {}
    var confirm: (ExtensionOffer) async -> Bool = { _ in false }
    var bindings: () -> [String: KeyCombo] = { [:] }
    var suggestedKeys: [String: KeyCombo?] = [:]
    let directory: URL
    private let ledgerFile: URL
    private var started = false
    private var errorObserver: NSObjectProtocol?

    init(profile: Profile) {
        directory = profile.directory.appending(path: "extensions", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        ledgerFile = directory.appending(path: "extensions.json")
        let saved = (try? Data(contentsOf: ledgerFile))
            .flatMap { try? Profile.decoder.decode(ExtensionLedger.self, from: $0) }
        ledger = saved ?? .fresh()
        let configuration = WKWebExtensionController.Configuration(identifier: ledger.controller)
        configuration.defaultWebsiteDataStore = DataStores.shared
        controller = WKWebExtensionController(configuration: configuration)
        if saved == nil { save() }
    }

    func start() {
        guard !started else { return }
        started = true
        errorObserver = NotificationCenter.default.addObserver(
            forName: WKWebExtensionContext.errorsDidUpdateNotification, object: nil, queue: .main
        ) { [weak self] note in
            let identifier = (note.object as AnyObject?).map(ObjectIdentifier.init)
            MainActor.assumeIsolated { self?.errorsUpdated(in: identifier) }
        }
        Task { [weak self] in
            guard let self else { return }
            for record in ledger.extensions where record.enabled {
                try? ExtensionShim.apply(to: package(of: record.id))
                await load(record)
            }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3600))
                await refreshIfStale()
            }
        }
    }

    func context(_ id: String) -> WKWebExtensionContext? {
        contexts[id]
    }

    func load(_ record: ExtensionRecord) async {
        guard contexts[record.id] == nil else { return }
        do {
            let extensionBundle = try await WKWebExtension(resourceBaseURL: package(of: record.id))
            let context = WKWebExtensionContext(for: extensionBundle)
            context.uniqueIdentifier = record.id
            if let origin = URL(string: "webkit-extension://\(record.id)/") {
                context.baseURL = origin
            }
            var record = record
            let workerPath = await Self.forgetWorkerRegistration(
                of: record.id, remembered: record.workerPath
            )
            if record.granted == nil {
                record.granted = Self.requested(of: extensionBundle)
            }
            if record.workerPath != workerPath {
                record.workerPath = workerPath
            }
            if record != self.record(record.id) {
                replace(record)
            }
            Self.grant(record.granted ?? .empty, to: context)
            Self.apply(record.answers, to: context)
            try controller.load(context)
            contexts[record.id] = context
            DataStores.markInteracted(context.baseURL)
            applyBindings(to: context, id: record.id)
            let problems = (extensionBundle.errors + context.errors).map(\.localizedDescription)
            loadErrors[record.id] = problems.isEmpty ? nil : problems.joined(separator: " ")
            writeIcon(of: extensionBundle, to: iconFile(of: record.id))
        } catch {
            loadErrors[record.id] = error.localizedDescription
        }
        changed()
    }

    private func errorsUpdated(in identifier: ObjectIdentifier?) {
        guard let (id, context) = contexts
            .first(where: { ObjectIdentifier($0.value) == identifier })
        else { return }
        let problems = (context.webExtension.errors + context.errors).map(\.localizedDescription)
        loadErrors[id] = problems.isEmpty ? nil : problems.joined(separator: " ")
        changed()
    }

    static func requested(of extensionBundle: WKWebExtension) -> GrantSet {
        GrantSet(
            permissions: extensionBundle.requestedPermissions.map(\.rawValue).sorted(),
            patterns: extensionBundle.requestedPermissionMatchPatterns.map(\.string).sorted()
        )
    }

    static func grant(_ grants: GrantSet, to context: WKWebExtensionContext) {
        for permission in grants.permissions {
            context.setPermissionStatus(
                .grantedExplicitly, for: WKWebExtension.Permission(rawValue: permission)
            )
        }
        for pattern in grants.patterns {
            if let match = try? WKWebExtension.MatchPattern(string: pattern) {
                context.setPermissionStatus(.grantedExplicitly, for: match)
            }
        }
    }

    static func offer(_ extensionBundle: WKWebExtension) -> ExtensionOffer {
        ExtensionOffer(
            name: extensionBundle.displayName ?? "Extension",
            version: extensionBundle.version ?? "",
            lines: PermissionWording.lines(
                permissions: extensionBundle.requestedPermissions.map(\.rawValue).sorted(),
                patterns: extensionBundle.requestedPermissionMatchPatterns.map(\.string).sorted()
            )
        )
    }

    private func writeIcon(of extensionBundle: WKWebExtension, to file: URL) {
        let size = CGSize(width: IconRaster.side, height: IconRaster.side)
        guard let image = extensionBundle.actionIcon(for: size) ?? extensionBundle.icon(for: size),
              let tiff = image.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
        else { return }
        try? png.write(to: file, options: .atomic)
    }

    func unload(_ id: String) {
        guard let context = contexts.removeValue(forKey: id) else { return }
        try? controller.unload(context)
    }

    func setEnabled(_ id: String, _ enabled: Bool) {
        guard var record = record(id), record.enabled != enabled else { return }
        record.enabled = enabled
        replace(record)
        if enabled {
            Task { await load(record) }
        } else {
            unload(id)
            changed()
        }
    }

    func remove(_ id: String) {
        let context = contexts[id]
        ledger.extensions.removeAll { $0.id == id }
        loadErrors[id] = nil
        save()
        Task {
            if let context {
                await clearData(of: context)
                unload(id)
            }
            try? FileManager.default.removeItem(at: folder(of: id))
            changed()
        }
    }

    func replace(_ record: ExtensionRecord) {
        if let index = ledger.extensions.firstIndex(where: { $0.id == record.id }) {
            ledger.extensions[index] = record
        } else {
            ledger.extensions.append(record)
        }
        save()
    }

    private func save() {
        guard let data = try? Profile.encoder.encode(ledger) else { return }
        try? data.write(to: ledgerFile, options: .atomic)
    }

    func views() -> [ExtensionView] {
        ledger.extensions.sorted { $0.installedAt < $1.installedAt }.map { record in
            let context = contexts[record.id]
            let manifest = context?.webExtension.manifest ?? [:]
            let action = context?.action(for: nil)
            let icon = iconFile(of: record.id)
            return ExtensionView(
                id: record.id,
                name: record.name,
                version: record.version,
                enabled: record.enabled,
                hasOptions: context?.optionsPageURL != nil,
                hasAction: manifest["action"] != nil || manifest["browser_action"] != nil,
                iconPath: FileManager.default.fileExists(atPath: icon.path) ? icon.path : nil,
                badge: action?.badgeText ?? "",
                error: loadErrors[record.id]
            )
        }
    }
}
