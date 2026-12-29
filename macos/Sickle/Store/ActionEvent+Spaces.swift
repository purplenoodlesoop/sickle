import Foundation

nonisolated extension SpaceAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .create(space): Event(kind: "spaceCreated", payload: ["space": Event.model(space)])
        case let .rename(id, name): Event(kind: "spaceRenamed", payload: [
                "id": id.rawValue, "name": name,
            ])
        case let .setIcon(id, icon): Event(kind: "spaceIconSet", payload: [
                "id": id.rawValue, "icon": icon,
            ])
        case let .reorder(order): Event(kind: "spacesReordered", payload: [
                "order": order.map(\.rawValue),
            ])
        case let .archive(id): Event(kind: "spaceArchived", payload: ["id": id.rawValue])
        case let .restore(id): Event(kind: "spaceRestored", payload: ["id": id.rawValue])
        case let .setArchiveInterval(id, interval): Event(kind: "archiveIntervalSet", payload: [
                "id": id.rawValue, "interval": interval.rawValue,
            ])
        case let .setSidebarWidth(id, width): Event(kind: "sidebarWidthSet", payload: [
                "id": id.rawValue, "width": Event.optional(width),
            ])
        case let .setPeek(id, scope): Event(kind: "peekSet", payload: [
                "id": id.rawValue, "scope": scope.rawValue,
            ])
        case let .setTheme(id, theme): Event(kind: "themeSet", payload: [
                "id": id.rawValue, "theme": theme.map { Event.model($0) } ?? NSNull(),
            ])
        case let .show(id): Event(kind: "spaceShown", payload: ["id": id.rawValue])
        case let .hide(id): Event(kind: "spaceHidden", payload: ["id": id.rawValue])
        case let .activate(id): Event(kind: "spaceActivated", payload: ["id": id.rawValue])
        case let .replace(old, new): Event(kind: "spaceReplaced", payload: [
                "id": old.rawValue, "by": new.rawValue,
            ])
        case let .remove(id): Event(kind: "spaceRemoved", payload: ["id": id.rawValue])
        }
    }
}

nonisolated extension HistoryAction {
    var event: ActionEvent {
        switch self {
        case let .visited(url, title, at): ActionEvent(kind: "pageVisited", payload: [
                "url": url.absoluteString, "title": title, "at": ActionEvent.date(at),
            ])
        case .clear: ActionEvent(kind: "historyCleared", payload: [:])
        }
    }
}

nonisolated extension SettingsAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .set(settings): Event(kind: "settingsReplaced", payload: [
                "settings": Event.model(settings),
            ])
        case let .bind(action, combo): Event(kind: "shortcutBound", payload: [
                "action": action, "combo": combo.map { Event.model($0) } ?? NSNull(),
            ])
        case let .externalLinks(target): Event(kind: "externalLinksSet", payload: [
                "target": target.rawValue,
            ])
        case let .rulesWithinSpace(enabled): Event(kind: "rulesWithinSpaceSet", payload: [
                "enabled": enabled,
            ])
        case let .autoplay(host, allowed): Event(kind: "autoplaySet", payload: [
                "host": host, "allowed": allowed,
            ])
        case let .pictureInPicture(host, enabled): Event(kind: "pictureInPictureSet", payload: [
                "host": host, "enabled": enabled,
            ])
        case let .blockingPaused(paused): Event(kind: "blockingPausedSet", payload: [
                "paused": paused,
            ])
        case let .blocking(host, enabled): Event(kind: "blockingSet", payload: [
                "host": host, "enabled": enabled,
            ])
        case let .capture(host, kind, granted): Event(kind: "captureAnswered", payload: [
                "host": host, "kind": kind.rawValue, "granted": granted,
            ])
        case let .forgetCapture(host, kind): Event(kind: "captureForgotten", payload: [
                "host": host, "kind": kind.rawValue,
            ])
        case let .appLink(host, scheme): Event(kind: "appLinkAllowed", payload: [
                "host": host, "scheme": scheme,
            ])
        case let .zoom(host, level): Event(kind: "zoomSet", payload: ["host": host, "level": level])
        }
    }
}

nonisolated extension RulesAction {
    var event: ActionEvent {
        switch self {
        case let .save(rule): ActionEvent(kind: "ruleSaved", payload: [
                "rule": ActionEvent.model(rule),
            ])
        case let .delete(id): ActionEvent(kind: "ruleDeleted", payload: ["id": id.rawValue])
        case let .move(id, to): ActionEvent(kind: "ruleMoved", payload: [
                "id": id.rawValue, "to": to,
            ])
        }
    }
}

nonisolated extension SplitAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .create(first, second): Event(kind: "splitCreated", payload: [
                "first": first.rawValue, "second": second.rawValue,
                "id": TabID.fresh().rawValue,
            ])
        case let .add(tab, split): Event(kind: "addedToSplit", payload: [
                "tab": tab.rawValue, "split": split.rawValue,
            ])
        case let .pop(pane): Event(kind: "panePopped", payload: ["pane": pane.rawValue])
        case let .focus(pane, at): Event(kind: "paneFocused", payload: [
                "pane": pane.rawValue, "at": Event.date(at),
            ])
        case let .setLayout(split, layout): Event(kind: "splitLaidOut", payload: [
                "split": split.rawValue, "layout": layout.rawValue,
            ])
        case let .setFractions(split, fractions): Event(kind: "splitResized", payload: [
                "split": split.rawValue, "fractions": fractions,
            ])
        case let .fromFolder(folder): Event(
                kind: "folderSplit",
                payload: ["folder": folder.rawValue]
            )
        case let .toFolder(split): Event(kind: "splitFolded", payload: ["split": split.rawValue])
        }
    }
}
