import CryptoKit
import Security
@testable import Sickle
import XCTest

final class ExtensionTests: XCTestCase {
    private let id = "mnjggcdmjocbbbhaepdhchncahnbgone"

    func testStoreLinksYieldTheExtensionID() {
        XCTAssertEqual(
            StoreLink.id(from: "https://chromewebstore.google.com/detail/sponsorblock/\(id)"), id
        )
        XCTAssertEqual(
            StoreLink.id(from: "https://chromewebstore.google.com/detail/\(id)?hl=en"), id
        )
        XCTAssertEqual(
            StoreLink.id(from: "https://chrome.google.com/webstore/detail/sponsorblock/\(id)"), id
        )
        XCTAssertEqual(StoreLink.id(from: "  \(id)\n"), id)
    }

    func testOtherTextIsNotAStoreLink() {
        XCTAssertNil(StoreLink.id(from: "https://example.com/detail/x/\(id)"))
        XCTAssertNil(StoreLink.id(from: "https://chromewebstore.google.com/category/extensions"))
        XCTAssertNil(StoreLink.id(from: "not a link"))
        XCTAssertNil(StoreLink.id(from: String(repeating: "z", count: 32)))
    }

    func testTheDownloadAndUpdateAddressesCarryTheID() {
        XCTAssertTrue(StoreLink.download(id)?.absoluteString.contains("id%3D\(id)%26uc") ?? false)
        XCTAssertTrue(
            StoreLink.updateCheck(id, version: "5.4.1")?.absoluteString
                .contains("id%3D\(id)%26v%3D5.4.1%26uc") ?? false
        )
    }

    func testAPlainZipPassesForLocalInstallsOnlyAndOtherDataNever() {
        let zip = Data([0x50, 0x4B, 0x03, 0x04] + [UInt8](repeating: 0, count: 20))
        XCTAssertEqual(CRX.zip(in: zip, expecting: nil), zip)
        XCTAssertNil(CRX.zip(in: zip, expecting: id))
        XCTAssertNil(CRX.zip(in: Data("<html>not a package</html>".utf8), expecting: nil))
    }

    func testASignedCRX3UnpacksOnlyWhenItsSignatureAndIDHold() throws {
        let zip = Data([0x50, 0x4B, 0x03, 0x04, 0x00, 0x00, 0x00, 0x00, 0x09, 0x09, 0x09, 0x09])
        let signed = try SignedPackage(zip: zip)
        XCTAssertEqual(CRX.zip(in: signed.crx, expecting: signed.id), zip)
        XCTAssertEqual(CRX.zip(in: signed.crx, expecting: nil), zip)
        XCTAssertNil(CRX.zip(in: signed.crx, expecting: String(repeating: "a", count: 32)))
        var tampered = signed.crx
        tampered[tampered.count - 1] = 0x42
        XCTAssertNil(CRX.zip(in: tampered, expecting: signed.id))
        var legacy = Data("Cr24".utf8) + Data([2, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0xAA, 0xBB])
        legacy += zip
        XCTAssertNil(CRX.zip(in: legacy, expecting: nil))
    }

    func testAnUpdateReplyMustPointAtGoogle() {
        let xml = """
        <updatecheck codebase="http://evil.example/x.crx" status="ok" version="9.0"/>
        """
        XCTAssertNil(UpdateReply.parse(xml))
    }

    func testAnUpdateReplyNamesTheVersionAndPackage() {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <gupdate xmlns="http://www.google.com/update2/response" protocol="2.0" server="prod">
        <app appid="\(id)" status="ok">
        <updatecheck codebase="https://clients2.googleusercontent.com/crx/blobs/x/\(
            id
        )_5_12_3_0.crx" \
        fp="1.abc" status="ok" version="5.12.3"/>
        </app>
        </gupdate>
        """
        let reply = UpdateReply.parse(xml)
        XCTAssertEqual(reply?.version, "5.12.3")
        XCTAssertEqual(reply?.codebase.lastPathComponent, "\(id)_5_12_3_0.crx")
    }

    func testANoUpdateReplyIsNotAnUpdate() {
        let xml = """
        <gupdate><app appid="\(id)" status="ok"><updatecheck status="noupdate"/></app></gupdate>
        """
        XCTAssertNil(UpdateReply.parse(xml))
    }

    func testPermissionsReadAsPlainSentences() {
        let lines = PermissionWording.lines(
            permissions: ["storage", "unlimitedStorage", "tabs"],
            patterns: ["*://*.youtube.com/*", "<all_urls>", "https://*/*"]
        )
        XCTAssertEqual(lines, [
            "Store data",
            "See the titles and addresses of all tabs",
            "Read and change youtube.com",
            "Read and change every site you visit",
        ])
    }
}

extension ExtensionTests {
    func testALedgerWithoutAnswersStillDecodesAndAnAnswerReplacesItsEarlierOne() throws {
        let json = """
        {"controller":"6A635C8C-2DE9-4F3F-A3B8-C06C935B7D97","extensions":[{"enabled":true,\
        "id":"abc","installedAt":"2026-10-27T01:52:30Z","name":"X","version":"1"}]}
        """
        var ledger = try Profile.decoder.decode(ExtensionLedger.self, from: Data(json.utf8))
        XCTAssertEqual(ledger.extensions.first?.answers, [])
        ledger.extensions[0].remember(RuntimeAnswer(
            kind: .url,
            value: "https://a/",
            granted: false
        ))
        ledger.extensions[0].remember(RuntimeAnswer(kind: .url, value: "https://a/", granted: true))
        let again = try Profile.decoder.decode(
            ExtensionLedger.self, from: Profile.encoder.encode(ledger)
        )
        XCTAssertEqual(
            again.extensions.first?.answers,
            [RuntimeAnswer(kind: .url, value: "https://a/", granted: true)]
        )
    }
}

final class GrantTests: XCTestCase {
    func testGrantSetsDifferenceAndUnionAndOldRecordsDecodeWithoutThem() throws {
        let held = GrantSet(permissions: ["storage"], patterns: ["*://a.example/*"])
        let wanted = GrantSet(permissions: ["storage", "cookies"], patterns: ["<all_urls>"])
        let extra = wanted.subtracting(held)
        XCTAssertEqual(extra, GrantSet(permissions: ["cookies"], patterns: ["<all_urls>"]))
        XCTAssertEqual(
            held.union(extra),
            GrantSet(
                permissions: ["storage", "cookies"],
                patterns: ["*://a.example/*", "<all_urls>"]
            )
        )
        XCTAssertTrue(wanted.subtracting(wanted).isEmpty)
        let old = Data("""
        {"enabled":true,"id":"x","installedAt":"2026-10-27T10:00:00Z","name":"X","version":"1"}
        """.utf8)
        let record = try Profile.decoder.decode(ExtensionRecord.self, from: old)
        XCTAssertNil(record.granted)
        XCTAssertNil(record.declinedVersion)
    }
}

struct SignedPackage {
    let crx: Data
    let id: String

    init(zip: Data) throws {
        let attributes: [CFString: Any] = [
            kSecAttrKeyType: kSecAttrKeyTypeRSA, kSecAttrKeySizeInBits: 2048,
        ]
        let key = try XCTUnwrap(SecKeyCreateRandomKey(attributes as CFDictionary, nil))
        let publicKey = try XCTUnwrap(SecKeyCopyPublicKey(key))
        let raw = try XCTUnwrap(SecKeyCopyExternalRepresentation(publicKey, nil)) as Data
        let spki = Self.spki(wrapping: raw)
        id = CRX.id(of: spki)
        let crxID = Data(SHA256.hash(data: spki).prefix(16))
        let signedData = Protobuf.encode([.init(number: 1, value: crxID)])
        var message = Data("CRX3 SignedData\u{0}".utf8)
        message += Data(UInt32(signedData.count).littleEndianBytes) + signedData + zip
        let signature = try XCTUnwrap(SecKeyCreateSignature(
            key, .rsaSignatureMessagePKCS1v15SHA256, message as CFData, nil
        )) as Data
        let proof = Protobuf.encode([
            .init(number: 1, value: spki), .init(number: 2, value: signature),
        ])
        let header = Protobuf.encode([
            .init(number: 2, value: proof), .init(number: 10000, value: signedData),
        ])
        var crx = Data("Cr24".utf8) + Data([3, 0, 0, 0])
        crx += Data(UInt32(header.count).littleEndianBytes) + header + zip
        self.crx = crx
    }

    private static func spki(wrapping rsaKey: Data) -> Data {
        let algorithm = Data([
            0x30, 0x0D, 0x06, 0x09, 0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x01, 0x05,
            0x00,
        ])
        let bits = der(0x03, Data([0]) + rsaKey)
        return der(0x30, algorithm + bits)
    }

    private static func der(_ tag: UInt8, _ content: Data) -> Data {
        var out = Data([tag])
        let count = content.count
        if count < 128 {
            out.append(UInt8(count))
        } else if count < 256 {
            out += Data([0x81, UInt8(count)])
        } else {
            out += Data([0x82, UInt8(count >> 8), UInt8(count & 0xFF)])
        }
        return out + content
    }
}
