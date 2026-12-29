import Foundation

nonisolated struct StrictRule: Codable, Hashable, Sendable {
    var includesSubdomains: Bool
    var until: Date
}

nonisolated struct TrustExceptions: Codable, Hashable, Sendable {
    var strict: [String: StrictRule] = [:]
    var bypassed: Set<String> = []

    static let empty = TrustExceptions()

    static let certificateCodes: Set<Int> = [
        NSURLErrorServerCertificateHasBadDate, NSURLErrorServerCertificateUntrusted,
        NSURLErrorServerCertificateHasUnknownRoot, NSURLErrorServerCertificateNotYetValid,
    ]

    static func isCertificateFailure(_ error: NSError) -> Bool {
        error.domain == NSURLErrorDomain && certificateCodes.contains(error.code)
    }

    func isStrict(_ host: String, at now: Date = Date()) -> Bool {
        let host = host.lowercased()
        if let rule = strict[host], rule.until > now { return true }
        var labels = host.split(separator: ".").dropFirst()
        while !labels.isEmpty {
            let parent = labels.joined(separator: ".")
            if let rule = strict[parent], rule.includesSubdomains, rule.until > now { return true }
            labels = labels.dropFirst()
        }
        return false
    }

    func allows(_ host: String) -> Bool {
        bypassed.contains(host.lowercased()) && !isStrict(host)
    }

    func canBypass(_ host: String) -> Bool {
        !isStrict(host)
    }

    func bypassing(_ host: String) -> TrustExceptions {
        var copy = self
        copy.bypassed.insert(host.lowercased())
        return copy
    }

    func noting(_ response: URLResponse, at now: Date = Date()) -> TrustExceptions {
        guard let http = response as? HTTPURLResponse, let url = http.url,
              url.scheme?.lowercased() == "https", let host = url.host()?.lowercased(),
              let header = http.value(forHTTPHeaderField: "Strict-Transport-Security"),
              let rule = Self.rule(from: header, at: now)
        else { return self }
        var copy = self
        if rule.until > now {
            copy.strict[host] = rule
        } else {
            copy.strict.removeValue(forKey: host)
        }
        return copy
    }

    static func rule(from header: String, at now: Date) -> StrictRule? {
        var age: Double?
        var subdomains = false
        for part in header.split(separator: ";") {
            let directive = part.trimmingCharacters(in: .whitespaces)
            let pieces = directive.split(separator: "=", maxSplits: 1).map {
                $0.trimmingCharacters(in: .whitespaces).trimmingCharacters(in: ["\""])
            }
            switch pieces.first?.lowercased() {
            case "max-age": age = pieces.count > 1 ? Double(pieces[1]) : nil
            case "includesubdomains": subdomains = true
            default: break
            }
        }
        guard let age else { return nil }
        return StrictRule(includesSubdomains: subdomains, until: now.addingTimeInterval(age))
    }

    func pruned(at now: Date = Date()) -> TrustExceptions {
        var copy = self
        copy.strict = strict.filter { $0.value.until > now }
        return copy
    }
}
