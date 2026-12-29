import Foundation
import MediaPlayer

final class MediaKeys {
    private let perform: (String) -> Void
    private var registered = false

    init(perform: @escaping (String) -> Void) {
        self.perform = perform
    }

    func update(playing: Bool, title: String) {
        register()
        let center = MPNowPlayingInfoCenter.default()
        if title.isEmpty, !playing {
            center.nowPlayingInfo = nil
            center.playbackState = .stopped
            return
        }
        center.nowPlayingInfo = [
            MPMediaItemPropertyTitle: title,
            MPNowPlayingInfoPropertyPlaybackRate: playing ? 1.0 : 0.0,
        ]
        center.playbackState = playing ? .playing : .paused
    }

    private func register() {
        guard !registered else { return }
        registered = true
        let commands = MPRemoteCommandCenter.shared()
        let bindings: [(MPRemoteCommand, String)] = [
            (commands.togglePlayPauseCommand, "toggle"),
            (commands.playCommand, "play"),
            (commands.pauseCommand, "pause"),
            (commands.nextTrackCommand, "skip"),
            (commands.previousTrackCommand, "back"),
        ]
        for (command, action) in bindings {
            command.isEnabled = true
            command.addTarget { [weak self] _ in
                MainActor.assumeIsolated { self?.perform(action) }
                return .success
            }
        }
    }
}
