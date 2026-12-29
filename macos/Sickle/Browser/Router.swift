import Foundation

nonisolated struct Routed {
    var space: SpaceID
    var tier: Tier
    var folder: FolderID?
    var littleWindow: Bool
    var byRule: Bool
}

nonisolated struct Router {
    let state: State

    func route(
        _ url: URL,
        sourceApp: String?,
        from current: SpaceID?,
        allowLittle: Bool
    ) -> Routed? {
        if let rule = state.rules.route(url, sourceApp: sourceApp),
           state.space(rule.target.space).map({ !$0.archived }) == true
        {
            return Routed(
                space: rule.target.space,
                tier: rule.target.tier,
                folder: rule.target.folder,
                littleWindow: rule.target.littleWindow && allowLittle,
                byRule: true
            )
        }
        guard let space = current ?? state.session.activeSpace ?? state.liveSpaces.first?.id
        else { return nil }
        return Routed(space: space, tier: .today, folder: nil, littleWindow: false, byRule: false)
    }
}
