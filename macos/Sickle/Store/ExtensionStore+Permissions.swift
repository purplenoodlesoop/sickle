import WebKit

extension ExtensionStore {
    func remember(_ answer: RuntimeAnswer, for context: WKWebExtensionContext) {
        guard var record = record(context.uniqueIdentifier) else { return }
        record.remember(answer)
        replace(record)
        Self.apply([answer], to: context)
    }

    static func apply(_ answers: [RuntimeAnswer], to context: WKWebExtensionContext) {
        for answer in answers {
            let status: WKWebExtensionContext.PermissionStatus = answer.granted
                ? .grantedExplicitly : .deniedExplicitly
            switch answer.kind {
            case .permission:
                context.setPermissionStatus(
                    status,
                    for: WKWebExtension.Permission(rawValue: answer.value)
                )
            case .pattern:
                if let pattern = try? WKWebExtension.MatchPattern(string: answer.value) {
                    context.setPermissionStatus(status, for: pattern)
                }
            case .url:
                if let url = URL(string: answer.value) {
                    context.setPermissionStatus(status, for: url)
                }
            }
        }
    }
}

extension ExtensionStore {
    /// The pattern that covers a site and its subdomains, from the host a tab shows.
    nonisolated static func sitePattern(for host: String) -> String {
        let base = host.lowercased().hasPrefix("www.") ? String(host.dropFirst(4)) : host
        return "*://*.\(base.lowercased())/*"
    }

    /// Turns an extension off on a site, or back on, and keeps the answer with the
    /// extension so it holds on every later load. Returns whether it now runs there.
    func toggleSite(_ id: String, host: String) -> Bool? {
        guard var record = record(id) else { return nil }
        let pattern = Self.sitePattern(for: host)
        let off = record.answers
            .contains { $0.kind == .pattern && $0.value == pattern && !$0.granted }
        if off {
            record.answers.removeAll { $0.kind == .pattern && $0.value == pattern }
        } else {
            record.remember(RuntimeAnswer(kind: .pattern, value: pattern, granted: false))
        }
        replace(record)
        if let context = context(id),
           let match = try? WKWebExtension.MatchPattern(string: pattern)
        {
            context.setPermissionStatus(off ? .requestedExplicitly : .deniedExplicitly, for: match)
            if off { Self.grant(record.granted ?? .empty, to: context) }
        }
        return off
    }
}
