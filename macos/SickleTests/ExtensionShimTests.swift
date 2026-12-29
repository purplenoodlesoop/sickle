import Foundation
@testable import Sickle
import XCTest

final class ExtensionShimTests: XCTestCase {
    private func package(manifest: [String: Any], files: [String: String]) throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appending(path: "shim-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: manifest)
            .write(to: root.appending(path: "manifest.json"))
        for (name, text) in files {
            try text.write(to: root.appending(path: name), atomically: true, encoding: .utf8)
        }
        return root
    }

    private func manifest(at root: URL) throws -> [String: Any] {
        let data = try Data(contentsOf: root.appending(path: "manifest.json"))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    func testAServiceWorkerIsWrappedAndPagesAndContentScriptsGetTheShimFirst() throws {
        let root = try package(
            manifest: [
                "manifest_version": 3,
                "background": ["service_worker": "background.js"],
                "content_scripts": [["matches": ["<all_urls>"], "js": ["content.js"]]],
                "action": ["default_popup": "popup.html"],
                "options_ui": ["page": "options.html"],
            ],
            files: [
                "background.js": "", "content.js": "",
                "popup.html": "<html><head><meta charset=utf-8></head><body></body></html>",
                "options.html": "<div>no head</div>",
            ]
        )
        try ExtensionShim.apply(to: root)
        let patched = try manifest(at: root)
        XCTAssertEqual(
            (patched["background"] as? [String: Any])?["service_worker"] as? String,
            ExtensionShim.backgroundFile
        )
        XCTAssertEqual(
            try String(
                contentsOf: root.appending(path: ExtensionShim.backgroundFile),
                encoding: .utf8
            ),
            "importScripts(\"/sickle-shim.js\", \"/background.js\");\n"
        )
        let scripts = (patched["content_scripts"] as? [[String: Any]])?.first?["js"] as? [String]
        XCTAssertEqual(scripts, ["sickle-shim.js", "content.js"])
        let popup = try String(contentsOf: root.appending(path: "popup.html"), encoding: .utf8)
        XCTAssertTrue(popup.hasPrefix("<html><head><script src=\"/sickle-shim.js\"></script><meta"))
        let options = try String(contentsOf: root.appending(path: "options.html"), encoding: .utf8)
        XCTAssertTrue(options.hasPrefix("<script src=\"/sickle-shim.js\"></script><div>"))
        XCTAssertTrue(
            try String(contentsOf: root.appending(path: ExtensionShim.file), encoding: .utf8)
                .contains("ResourceType: resourceTypes")
        )
    }

    func testAModuleWorkerAndOldStyleScriptsAreHandledAndApplyingTwiceChangesNothing() throws {
        let module = try package(
            manifest: ["background": ["service_worker": "sw.js", "type": "module"]],
            files: ["sw.js": ""]
        )
        try ExtensionShim.apply(to: module)
        XCTAssertEqual(
            try String(
                contentsOf: module.appending(path: ExtensionShim.backgroundFile),
                encoding: .utf8
            ),
            "import \"/sickle-shim.js\";\nimport \"/sw.js\";\n"
        )
        let old = try package(
            manifest: ["manifest_version": 2, "background": ["scripts": ["a.js", "b.js"]]],
            files: ["a.js": "", "b.js": ""]
        )
        try ExtensionShim.apply(to: old)
        try ExtensionShim.apply(to: old)
        let scripts =
            try (manifest(at: old)["background"] as? [String: Any])?["scripts"] as? [String]
        XCTAssertEqual(scripts, ["sickle-shim.js", "a.js", "b.js"])
    }

    func testPagesOutsideThePackageAreNeverTouchedAndTheTagFollowsTheDoctype() throws {
        let root = try package(
            manifest: [
                "action": ["default_popup": "../../outside.html"],
                "options_page": "/page.html",
            ],
            files: ["page.html": "<!DOCTYPE html>\n<body>x</body>"]
        )
        let outside = root.deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "outside.html")
        try "<html></html>".write(to: outside, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: outside) }
        try ExtensionShim.apply(to: root)
        XCTAssertEqual(try String(contentsOf: outside, encoding: .utf8), "<html></html>")
        let page = try String(contentsOf: root.appending(path: "page.html"), encoding: .utf8)
        XCTAssertTrue(page.hasPrefix("<!DOCTYPE html><script src=\"/sickle-shim.js\"></script>\n"))
        XCTAssertNil(ExtensionShim.contained("../x.html", in: root))
        XCTAssertNil(ExtensionShim.contained("a/../../x.html", in: root))
        XCTAssertNotNil(ExtensionShim.contained("/popup/index.html", in: root))
    }
}
