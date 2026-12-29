import Foundation

extension ExtensionStore {
    func folder(of id: String) -> URL {
        directory.appending(path: id, directoryHint: .isDirectory)
    }

    func package(of id: String) -> URL {
        folder(of: id).appending(path: "package", directoryHint: .isDirectory)
    }

    func iconFile(of id: String) -> URL {
        folder(of: id).appending(path: "icon.png")
    }

    func record(_ id: String) -> ExtensionRecord? {
        ledger.extensions.first { $0.id == id }
    }

    func record(storeID: String) -> ExtensionRecord? {
        ledger.extensions.first { $0.storeID == storeID }
    }
}
