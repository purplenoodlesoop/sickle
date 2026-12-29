@testable import Sickle
import XCTest

@MainActor
final class DownloadsTests: XCTestCase {
    func testDownloadsGoToTheUsersDownloadsFolderRatherThanTheSandboxContainer() {
        let folder = Downloads.folder.path
        XCTAssertFalse(folder.contains("/Library/Containers/"), folder)
        XCTAssertTrue(folder.hasSuffix("/Downloads"), folder)
    }
}
