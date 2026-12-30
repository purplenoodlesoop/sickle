import ExtensionFoundation

extension AppExtensionPoint {
    /// Where an application may offer passwords to Sickle, as `app.sickle.passwords`. Any may:
    /// macOS keeps such an extension off until the owner of the Mac allows it.
    @Definition
    static var passwords: AppExtensionPoint {
        Name("passwords")
        UserInterface(false)
        Scope(restriction: .none)
    }
}

/// What Sickle asks an extension: which user names belong on a page, or the password of a picked
/// one. The page is the origin of the frame that holds the field, as WebKit knows it.
nonisolated struct PasswordQuestion: Codable {
    var page: String
    var pick: String?
}

nonisolated struct PasswordAnswer: Codable {
    var offers: [Offer]?
    var login: PasswordLogin?

    nonisolated struct Offer: Codable {
        var id: String
        var username: String
        /// What the app calls the entry. It is told before anything is unlocked, so an app
        /// sends it only for entries that share a user name on the page.
        var name: String?
    }

    /// The name of an offer that its user name alone does not tell from another.
    func telling(_ offer: Offer) -> String? {
        let alike = (offers ?? []).filter { $0.username == offer.username }
        return alike.count > 1 ? offer.name.flatMap { $0.isEmpty ? nil : $0 } : nil
    }
}

nonisolated struct PasswordLogin: Codable {
    var username: String
    var password: String
}
