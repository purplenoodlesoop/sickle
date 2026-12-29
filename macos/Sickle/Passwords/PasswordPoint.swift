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
    }
}

nonisolated struct PasswordLogin: Codable {
    var username: String
    var password: String
}
