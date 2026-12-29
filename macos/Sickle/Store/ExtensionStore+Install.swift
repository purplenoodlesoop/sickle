import Foundation
import WebKit

extension ExtensionStore {
    func install(link: String) async -> String? {
        guard let storeID = StoreLink.id(from: link), let url = StoreLink.download(storeID) else {
            return ExtensionPackage.Failure.notAStoreLink.localizedDescription
        }
        guard record(storeID: storeID) == nil else {
            return ExtensionPackage.Failure.alreadyInstalled.localizedDescription
        }
        do {
            let data = try await fetch(url)
            try await install(data, as: storeID, storeID: storeID)
            return nil
        } catch ExtensionPackage.Failure.cancelled {
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    func install(file url: URL) async -> String? {
        let id = ExtensionRecord.freshID()
        do {
            if url.hasDirectoryPath {
                let staging = stagingPackage(for: id)
                try await Task.detached { try ExtensionPackage.copy(folder: url, into: staging) }
                    .value
                try await commit(id: id, storeID: nil)
            } else {
                try await install(Data(contentsOf: url), as: id, storeID: nil)
            }
            return nil
        } catch ExtensionPackage.Failure.cancelled {
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    private func stagingPackage(for id: String) -> URL {
        directory.appending(path: ".staging-\(id)", directoryHint: .isDirectory)
            .appending(path: "package", directoryHint: .isDirectory)
    }

    private func install(_ data: Data, as id: String, storeID: String?) async throws {
        let staging = stagingPackage(for: id)
        try await Task.detached {
            try ExtensionPackage.unpack(data, into: staging, expecting: storeID)
        }.value
        try await commit(id: id, storeID: storeID)
    }

    private func discard(_ staging: URL) {
        try? FileManager.default.removeItem(at: staging.deletingLastPathComponent())
    }

    private func commit(id: String, storeID: String?) async throws {
        let staging = stagingPackage(for: id)
        let extensionBundle = try await WKWebExtension(resourceBaseURL: staging)
        guard await confirm(Self.offer(extensionBundle)) else {
            discard(staging)
            throw ExtensionPackage.Failure.cancelled
        }
        let record = ExtensionRecord(
            id: id,
            storeID: storeID,
            name: extensionBundle.displayName ?? extensionBundle.displayShortName ?? id,
            version: extensionBundle.version ?? "",
            enabled: true,
            installedAt: Date(),
            granted: Self.requested(of: extensionBundle)
        )
        try ExtensionShim.apply(to: staging)
        try swapIn(staging, for: record)
    }

    private func swapIn(_ staging: URL, for record: ExtensionRecord) throws {
        unload(record.id)
        let files = FileManager.default
        let destination = package(of: record.id)
        try files.createDirectory(at: folder(of: record.id), withIntermediateDirectories: true)
        try? files.removeItem(at: destination)
        try files.moveItem(at: staging, to: destination)
        discard(staging)
        replace(record)
        changed()
        if record.enabled {
            Task { await load(record) }
        }
    }

    func checkUpdates() async -> String {
        var updated = 0
        for record in ledger.extensions {
            guard let storeID = record.storeID,
                  let url = StoreLink.updateCheck(storeID, version: record.version),
                  let xml = try? await fetchText(url), let reply = UpdateReply.parse(xml),
                  reply.version != record.version, reply.version != record.declinedVersion,
                  let data = try? await fetch(reply.codebase)
            else { continue }
            if await (try? update(record, with: data, to: reply.version)) != nil {
                updated += 1
            }
        }
        try? Date().formatted(.iso8601).write(to: checkedMarker, atomically: true, encoding: .utf8)
        return updated == 0 ? "Everything is up to date" : "Updated \(updated)"
    }

    private var checkedMarker: URL { directory.appending(path: "updates.checked") }

    func refreshIfStale() async {
        guard ledger.extensions.contains(where: { $0.storeID != nil }) else { return }
        let modified = (try? checkedMarker.resourceValues(forKeys: [.contentModificationDateKey]))?
            .contentModificationDate
        if let modified, Date().timeIntervalSince(modified) < 24 * 3600 { return }
        _ = await checkUpdates()
    }

    private func update(
        _ record: ExtensionRecord,
        with data: Data,
        to version: String
    ) async throws {
        let staging = stagingPackage(for: record.id)
        let storeID = record.storeID
        try await Task.detached {
            try ExtensionPackage.unpack(data, into: staging, expecting: storeID)
        }.value
        let extensionBundle = try await WKWebExtension(resourceBaseURL: staging)
        var next = record
        next.version = version
        let wanted = Self.requested(of: extensionBundle)
        let held = record.granted ?? wanted
        let extra = wanted.subtracting(held)
        if !extra.isEmpty {
            let offer = ExtensionOffer(
                name: record.name,
                version: version,
                lines: PermissionWording.lines(
                    permissions: extra.permissions.sorted(), patterns: extra.patterns.sorted()
                ),
                verb: "Update"
            )
            guard await confirm(offer) else {
                next.version = record.version
                next.declinedVersion = version
                replace(next)
                discard(staging)
                throw ExtensionPackage.Failure.cancelled
            }
        }
        next.granted = held.union(extra)
        next.declinedVersion = nil
        try ExtensionShim.apply(to: staging)
        try swapIn(staging, for: next)
    }

    private func fetch(_ url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status != 204 else { throw ExtensionPackage.Failure.notInStore }
        guard (200 ..< 300).contains(status)
        else { throw ExtensionPackage.Failure.download(status) }
        return data
    }

    private func fetchText(_ url: URL) async throws -> String {
        let data = try await fetch(url)
        return String(bytes: data, encoding: .utf8) ?? ""
    }
}
