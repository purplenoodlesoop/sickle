import Foundation
import WebKit

extension ExtensionStore {
    func clearData(of context: WKWebExtensionContext) async {
        let types = WKWebExtensionController.allExtensionDataTypes
        let record: WKWebExtension.DataRecord? = await withCheckedContinuation { continuation in
            controller
                .fetchDataRecord(ofTypes: types, for: context) { continuation.resume(returning: $0)
                }
        }
        guard let record else { return }
        await controller.removeData(ofTypes: types, from: [record])
    }

    static func forgetWorkerRegistration(of id: String, remembered: String?) async -> String? {
        let files = FileManager.default
        guard let root = websiteDataRoot else { return remembered }
        if let remembered {
            let origin = root.appending(path: remembered)
            if files.fileExists(atPath: origin.appending(path: "origin").path) {
                try? files.removeItem(at: origin.appending(path: "ServiceWorkers"))
                return remembered
            }
        }
        for top in Self.contents(of: root) {
            for origin in Self.contents(of: top) {
                guard let data = try? Data(contentsOf: origin.appending(path: "origin")),
                      let text = String(data: data, encoding: .isoLatin1),
                      text.contains("webkit-extension"), text.contains(id) else { continue }
                try? files.removeItem(at: origin.appending(path: "ServiceWorkers"))
                return "\(top.lastPathComponent)/\(origin.lastPathComponent)"
            }
        }
        return nil
    }

    private static var websiteDataRoot: URL? {
        DataStores.generalStorage
            ?? FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first?
            .appending(path: "WebKit/WebsiteData/Default", directoryHint: .isDirectory)
    }

    private static func contents(of directory: URL) -> [URL] {
        (try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ))
            ?? []
    }
}
