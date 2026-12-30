import AppKit
import WebKit

/// What an update asks before it restarts Sickle: whether it would come in between, and what
/// would not be there again afterwards.
extension AppContext {
    var standing: WindowStanding {
        let shown = windows.controllers.compactMap(\.window)
        let open = registry.live.filter { !$0.isPrivate }
        let isWatched = plays.isInUse(playing: registry.live.contains(where: \.isPlaying))
        return WindowStanding(
            busy: isWatched
                || NSApp.modalWindow != nil
                || pictureInPicture.isShowing
                || registry.signIn.isBusy
                || PasswordAppsWindow.isOpen
                || windows.controllers.contains { $0.peek.isShowing }
                || shown.contains {
                    $0.attachedSheet != nil || $0.isMiniaturized || $0.styleMask
                        .contains(.fullScreen)
                },
            downloads: Int64(downloads.unfinished),
            privateWindows: Int64(windows.controllers.count { $0.space?.isPrivate == true }),
            littleWindows: Int64(windows.little.count { !$0.isBlank }),
            typedPages: Int64(open.count(where: \.holdingInput)),
            capturingPages: Int64(open.count(where: \.capturing))
        )
    }

    func wireStanding() {
        store.standing = { [weak self] in self?.standing }
        registry.signIn.changed = { [weak self] in self?.standings.changed() }
        standings.changed()
    }

    /// WebKit gives back the pages that were open with their history and their place, as it
    /// does for the ones asleep. The rest of the session the core writes itself.
    func keepPages() {
        for host in registry.live {
            registry.remember(host)
        }
        registry.sessions.settle()
    }
}
