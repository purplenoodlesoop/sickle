import CryptoKit
import Foundation
import Security

nonisolated enum CRX {
    struct Proof {
        var key: Data
        var signature: Data
        var elliptic: Bool
    }

    static func zip(in data: Data, expecting id: String?) -> Data? {
        guard data.count >= 16 else { return nil }
        if data.starts(with: [0x50, 0x4B]) { return id == nil ? data : nil }
        guard data.starts(with: Array("Cr24".utf8)), data.uint32(at: 4) == 3 else { return nil }
        let length = Int(data.uint32(at: 8))
        let start = 12 + length
        guard length > 0, start < data.count else { return nil }
        let header = data.subdata(in: (data.startIndex + 12) ..< (data.startIndex + start))
        let payload = data.subdata(in: (data.startIndex + start) ..< data.endIndex)
        guard verified(header: header, payload: payload, expecting: id) else { return nil }
        return payload
    }

    static func verified(header: Data, payload: Data, expecting id: String?) -> Bool {
        let fields = Protobuf.fields(in: header)
        guard let signed = fields.first(where: { $0.number == 10000 })?.value,
              let crxID = Protobuf.fields(in: signed).first(where: { $0.number == 1 })?.value,
              crxID.count == 16
        else { return false }
        let declared = Self.id(ofHash: crxID)
        if let id, id != declared { return false }
        var message = Data("CRX3 SignedData\u{0}".utf8)
        message += Data(UInt32(signed.count).littleEndianBytes)
        message += signed
        message += payload
        return fields.compactMap(proof).contains { proof in
            Self.id(of: proof.key) == declared && verify(proof, over: message)
        }
    }

    private static func proof(_ field: Protobuf.Field) -> Proof? {
        guard field.number == 2 || field.number == 3 else { return nil }
        let parts = Protobuf.fields(in: field.value)
        guard let key = parts.first(where: { $0.number == 1 })?.value,
              let signature = parts.first(where: { $0.number == 2 })?.value else { return nil }
        return Proof(key: key, signature: signature, elliptic: field.number == 3)
    }

    static func id(of publicKey: Data) -> String {
        id(ofHash: Data(SHA256.hash(data: publicKey).prefix(16)))
    }

    private static func id(ofHash hash: Data) -> String {
        hash.map { byte in
            let high = Character(UnicodeScalar(UInt8(ascii: "a") + (byte >> 4)))
            let low = Character(UnicodeScalar(UInt8(ascii: "a") + (byte & 0x0F)))
            return String(high) + String(low)
        }
        .joined()
    }

    private static func verify(_ proof: Proof, over message: Data) -> Bool {
        guard let raw = DER.subjectPublicKey(in: proof.key) else { return false }
        let attributes: [CFString: Any] = [
            kSecAttrKeyType: proof.elliptic ? kSecAttrKeyTypeECSECPrimeRandom : kSecAttrKeyTypeRSA,
            kSecAttrKeyClass: kSecAttrKeyClassPublic,
        ]
        guard let key = SecKeyCreateWithData(raw as CFData, attributes as CFDictionary, nil)
        else { return false }
        let algorithm: SecKeyAlgorithm = proof.elliptic
            ? .ecdsaSignatureMessageX962SHA256 : .rsaSignatureMessagePKCS1v15SHA256
        return SecKeyVerifySignature(
            key, algorithm, message as CFData, proof.signature as CFData, nil
        )
    }
}

nonisolated enum Protobuf {
    struct Field {
        var number: Int
        var value: Data
    }

    static func fields(in data: Data) -> [Field] {
        var fields: [Field] = []
        var index = data.startIndex
        while index < data.endIndex {
            guard let tag = varint(data, &index) else { break }
            let number = Int(tag >> 3)
            switch tag & 0x7 {
            case 0:
                guard varint(data, &index) != nil else { return fields }
            case 1:
                index += 8
            case 2:
                guard let length = varint(data, &index), length <= UInt64(data.endIndex - index)
                else { return fields }
                let end = index + Int(length)
                fields.append(Field(number: number, value: data.subdata(in: index ..< end)))
                index = end
            case 5:
                index += 4
            default:
                return fields
            }
        }
        return fields
    }

    static func varint(_ data: Data, _ index: inout Data.Index) -> UInt64? {
        var value: UInt64 = 0
        var shift: UInt64 = 0
        while index < data.endIndex, shift < 64 {
            let byte = data[index]
            index += 1
            value |= UInt64(byte & 0x7F) << shift
            if byte & 0x80 == 0 { return value }
            shift += 7
        }
        return nil
    }

    static func encode(_ fields: [Field]) -> Data {
        var out = Data()
        for field in fields {
            out += varintBytes(UInt64(field.number << 3 | 2))
            out += varintBytes(UInt64(field.value.count))
            out += field.value
        }
        return out
    }

    static func varintBytes(_ value: UInt64) -> Data {
        var value = value
        var out = Data()
        repeat {
            var byte = UInt8(value & 0x7F)
            value >>= 7
            if value != 0 { byte |= 0x80 }
            out.append(byte)
        } while value != 0
        return out
    }
}

nonisolated enum DER {
    static func subjectPublicKey(in spki: Data) -> Data? {
        var index = spki.startIndex
        guard tag(spki, &index) == 0x30, length(spki, &index) != nil,
              tag(spki, &index) == 0x30, let algorithmLength = length(spki, &index)
        else { return nil }
        index += algorithmLength
        guard tag(spki, &index) == 0x03, let bits = length(spki, &index), bits > 1,
              index + bits <= spki.endIndex, spki[index] == 0 else { return nil }
        return spki.subdata(in: (index + 1) ..< (index + bits))
    }

    private static func tag(_ data: Data, _ index: inout Data.Index) -> UInt8? {
        guard index < data.endIndex else { return nil }
        defer { index += 1 }
        return data[index]
    }

    private static func length(_ data: Data, _ index: inout Data.Index) -> Int? {
        guard index < data.endIndex else { return nil }
        let first = Int(data[index])
        index += 1
        guard first & 0x80 != 0 else { return first }
        let width = first & 0x7F
        guard (1 ... 4).contains(width), index + width <= data.endIndex else { return nil }
        var value = 0
        for _ in 0 ..< width {
            value = value << 8 | Int(data[index])
            index += 1
        }
        return value
    }
}

nonisolated extension Data {
    func uint32(at offset: Int) -> UInt32 {
        let base = startIndex + offset
        return UInt32(self[base]) | UInt32(self[base + 1]) << 8
            | UInt32(self[base + 2]) << 16 | UInt32(self[base + 3]) << 24
    }
}

nonisolated extension UInt32 {
    var littleEndianBytes: [UInt8] {
        [UInt8(self & 0xFF), UInt8(self >> 8 & 0xFF), UInt8(self >> 16 & 0xFF), UInt8(self >> 24)]
    }
}
