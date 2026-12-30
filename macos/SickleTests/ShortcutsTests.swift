@testable import Sickle
import XCTest

@MainActor
final class ShortcutsTests: XCTestCase {
    func testAChangedShortcutArrivesAsItIsNow() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        let store = AppStore(profile: Profile(directory: folder))
        var heard: [[String: KeyCombo]] = []
        store.observeShortcuts { heard.append($0) }
        for key in ["j", "k"] {
            let changed = ["newTab": KeyCombo(key, command: true)]
            let json = try String(decoding: Profile.encoder.encode(changed), as: UTF8.self)
            store.apply(1, [CoreChange(concern: "shortcuts", json: json)])
            XCTAssertEqual(heard.last, changed)
        }
        XCTAssertEqual(heard.count, 2)
    }
}
