import Foundation

final class SessionTrust {
    private(set) var exceptions: TrustExceptions
    private let file: URL?

    init(profile: Profile?) {
        file = profile?.directory.appending(path: "strict.json")
        let stored = file.flatMap { try? Data(contentsOf: $0) }
            .flatMap { try? Profile.decoder.decode(TrustExceptions.self, from: $0) }
        exceptions = TrustExceptions(strict: stored?.pruned().strict ?? [:])
    }

    func allows(_ host: String) -> Bool { exceptions.allows(host) }

    func canBypass(_ host: String) -> Bool { exceptions.canBypass(host) }

    func bypass(_ host: String) {
        exceptions = exceptions.bypassing(host)
    }

    func note(_ response: URLResponse) {
        let next = exceptions.noting(response)
        guard next.strict != exceptions.strict else { return }
        exceptions = next
        guard let file else { return }
        let record = TrustExceptions(strict: next.strict)
        Task.detached(priority: .utility) {
            guard let data = try? Profile.encoder.encode(record) else { return }
            try? data.write(to: file, options: .atomic)
        }
    }
}
