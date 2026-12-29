import Foundation
import WebKit

extension TabHost {
    static let trustScheme = "sickle-trust"

    func bypassLink(for failure: NSError, url: URL) -> URL? {
        guard TrustExceptions.isCertificateFailure(failure), let host = url.host(),
              trust.canBypass(host) else { return nil }
        let token = UUID().uuidString
        pendingTrust = PendingTrust(host: host, token: token, url: url)
        return URL(string: "\(Self.trustScheme)://\(token)")
    }

    func consumeTrustRequest(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == Self.trustScheme else { return false }
        defer { pendingTrust = nil }
        guard let pending = pendingTrust, url.host()?.lowercased() == pending.token.lowercased()
        else { return true }
        trust.bypass(pending.host)
        webView.load(URLRequest(url: pending.url))
        return true
    }

    func serverTrustDisposition(
        for space: URLProtectionSpace
    ) -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard space.serverTrust != nil, trust.allows(space.host) else {
            return (.performDefaultHandling, nil)
        }
        return (.useCredential, nil)
    }
}

struct PendingTrust {
    var host: String
    var token: String
    var url: URL
}
