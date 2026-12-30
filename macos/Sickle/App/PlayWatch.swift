import Foundation

/// Whoever watches or listens leaves the keyboard alone. What plays counts as use of the Mac, and
/// as after a touch, ten minutes have to pass once it ends: a film may only be paused.
@MainActor
final class PlayWatch {
    private let rest: Duration
    private let rested: () -> Void
    private var isPlaying = false
    private var resting: Task<Void, Never>?

    init(rest: Duration = .seconds(600), rested: @escaping () -> Void) {
        self.rest = rest
        self.rested = rested
    }

    func isInUse(playing: Bool) -> Bool {
        if playing != isPlaying {
            isPlaying = playing
            resting?.cancel()
            resting = playing ? nil : Task { [weak self, rest] in
                try? await Task.sleep(for: rest)
                guard !Task.isCancelled, let self else { return }
                resting = nil
                rested()
            }
        }
        return playing || resting != nil
    }
}
