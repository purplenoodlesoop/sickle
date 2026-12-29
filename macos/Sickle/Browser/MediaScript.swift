import Foundation
import WebKit

enum MediaScript {
    static let handler = "sickleMedia"

    static let source = """
    (() => {
      const report = () => {
        const media = Array.from(document.querySelectorAll('video, audio'));
        const playing = media.filter(m => !m.paused && !m.ended && m.readyState > 2);
        const hasVideo = playing.some(m => m.tagName === 'VIDEO');
        const title = (navigator.mediaSession && navigator.mediaSession.metadata
          && navigator.mediaSession.metadata.title) || document.title;
        const muted = playing.length > 0 && playing.every(m => m.muted);
        window.webkit.messageHandlers.\(handler).postMessage({
          playing: playing.length > 0, hasVideo, title, muted
        });
      };
      for (const event of ['play', 'playing', 'pause', 'ended', 'volumechange']) {
        document.addEventListener(event, report, true);
      }
      document.addEventListener('visibilitychange', report);
      let lastProgress = 0;
      const progress = (e) => {
        const v = e.target;
        if (!(v instanceof HTMLVideoElement) || !v.hasAttribute('data-sickle-pip')) return;
        const now = Date.now();
        if (e.type === 'timeupdate' && now - lastProgress < 900) return;
        lastProgress = now;
        const framed = window.__sicklePip && window.__sicklePip.framed
          ? (\(region))(v) : {};
        window.webkit.messageHandlers.\(handler).postMessage({ progress: Object.assign(framed, {
          t: v.currentTime, d: v.duration || 0, w: v.videoWidth, h: v.videoHeight
        }) });
      };
      for (const event of ['timeupdate', 'seeked', 'loadedmetadata', 'resize']) {
        document.addEventListener(event, progress, true);
      }
    })();
    """

    private static let all = "document.querySelectorAll('video, audio')"

    static func control(_ action: String) -> String {
        switch action {
        case "play":
            "\(all).forEach(m => { if (m.paused) m.play(); })"
        case "pause":
            "\(all).forEach(m => m.pause())"
        case "toggle":
            """
            (() => { const m = Array.from(\(all));
              const playing = m.filter(x => !x.paused);
              if (playing.length) playing.forEach(x => x.pause());
              else m.slice(0, 1).forEach(x => x.play()); })()
            """
        case "mute":
            "\(all).forEach(m => { m.muted = !m.muted; })"
        case "skip":
            "\(all).forEach(m => { if (!m.paused) m.currentTime += 15; })"
        case "back":
            "\(all).forEach(m => { if (!m.paused) m.currentTime -= 15; })"
        case "back10":
            "\(all).forEach(m => { if (!m.paused) m.currentTime -= 10; })"
        case "forward10":
            "\(all).forEach(m => { if (!m.paused) m.currentTime += 10; })"
        case "frame":
            frame
        case "fill":
            fill
        case "unfill":
            unfill
        default:
            ""
        }
    }
}

nonisolated struct MediaState: Hashable, Sendable {
    var playing: Bool
    var hasVideo: Bool
    var title: String
    var muted: Bool

    static let silent = MediaState(playing: false, hasVideo: false, title: "", muted: false)

    init(playing: Bool, hasVideo: Bool, title: String, muted: Bool) {
        self.playing = playing
        self.hasVideo = hasVideo
        self.title = title
        self.muted = muted
    }

    init?(message: Any) {
        guard let body = message as? [String: Any] else { return nil }
        playing = body["playing"] as? Bool ?? false
        hasVideo = body["hasVideo"] as? Bool ?? false
        title = body["title"] as? String ?? ""
        muted = body["muted"] as? Bool ?? false
    }
}

nonisolated extension MediaState {
    static func merged(_ frames: [String: MediaState]) -> MediaState {
        let playing = frames.filter(\.value.playing)
        guard !playing.isEmpty else { return .silent }
        let main = playing["main"]
        let title = main?.title ?? playing.values.map(\.title).first { !$0.isEmpty } ?? ""
        return MediaState(
            playing: true,
            hasVideo: playing.values.contains { $0.hasVideo },
            title: title,
            muted: playing.values.allSatisfy(\.muted)
        )
    }
}
