import Foundation

/// An action as the event the Dart core applies: its name and its payload in the
/// profile's own JSON formats, so a tab, Space, folder or rule travels exactly as it
/// is saved.
nonisolated struct ActionEvent {
    let kind: String
    let payload: [String: Any]

    var json: String {
        let object: [String: Any] = ["kind": kind, "payload": payload]
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let text = String(data: data, encoding: .utf8)
        else { return "{}" }
        return text
    }

    static func date(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }

    static func model(_ value: some Encodable) -> Any {
        guard let data = try? Profile.encoder.encode(value),
              let object = try? JSONSerialization.jsonObject(
                  with: data, options: [.fragmentsAllowed]
              )
        else { return NSNull() }
        return object
    }

    static func placement(_ placement: Placement) -> [String: Any] {
        switch placement.slot {
        case .root: ["index": placement.index]
        case let .folder(id): ["folder": id.rawValue, "index": placement.index]
        }
    }

    static func ids(_ ids: Set<TabID>) -> [String] {
        ids.map(\.rawValue).sorted()
    }

    static func optional(_ value: Any?) -> Any {
        value ?? NSNull()
    }
}

nonisolated extension Action {
    var event: ActionEvent {
        switch self {
        case let .tab(action): action.event
        case let .folder(action): action.event
        case let .archive(action): action.event
        case let .space(action): action.event
        case let .history(action): action.event
        case let .settings(action): action.event
        case let .rules(action): action.event
        case let .split(action): action.event
        }
    }
}

nonisolated extension TabAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .open(tab, space, select): Event(kind: "tabOpened", payload: [
                "tab": Event.model(tab), "space": space.rawValue, "select": select,
            ])
        case let .select(id, at): Event(kind: "tabSelected", payload: [
                "id": id.rawValue, "at": Event.date(at),
            ])
        case let .close(id, at, live): Event(kind: "tabClosed", payload: [
                "id": id.rawValue, "at": Event.date(at), "live": Event.ids(live),
            ])
        case let .togglePin(id): Event(kind: "pinToggled", payload: ["id": id.rawValue])
        case let .toggleFavorite(id, into): Event(kind: "favoriteToggled", payload: [
                "id": id.rawValue, "into": into.rawValue,
            ])
        case let .remove(id): Event(kind: "tabRemoved", payload: ["id": id.rawValue])
        case let .navigated(id, url, title): Event(kind: "tabNavigated", payload: [
                "id": id.rawValue, "url": url.absoluteString, "title": title,
            ])
        case let .titled(id, title): Event(kind: "tabTitled", payload: [
                "id": id.rawValue, "title": title,
            ])
        case let .scrolled(id, y): Event(kind: "tabScrolled", payload: ["id": id.rawValue, "y": y])
        case let .rename(id, name): Event(kind: "tabRenamed", payload: [
                "id": id.rawValue, "name": Event.optional(name),
            ])
        case let .setEmoji(id, emoji): Event(kind: "emojiSet", payload: [
                "id": id.rawValue, "emoji": Event.optional(emoji),
            ])
        case let .icon(id, url): Event(kind: "iconFound", payload: [
                "id": id.rawValue, "url": Event.optional(url?.absoluteString),
            ])
        case let .pin(id): Event(kind: "tabPinned", payload: ["id": id.rawValue])
        case let .unpin(id): Event(kind: "tabUnpinned", payload: ["id": id.rawValue])
        case let .favorite(id): Event(kind: "tabFavorited", payload: ["id": id.rawValue])
        case let .reorderFavorite(id, to): Event(kind: "favoriteReordered", payload: [
                "id": id.rawValue, "to": to,
            ])
        case let .unfavorite(id, into): Event(kind: "tabUnfavorited", payload: [
                "id": id.rawValue, "into": into.rawValue,
            ])
        case let .resetHome(id): Event(kind: "homeReset", payload: ["id": id.rawValue])
        case let .setHome(id): Event(kind: "homeSet", payload: ["id": id.rawValue])
        case let .move(id, space, placement): Event(kind: "tabMoved", payload: [
                "id": id.rawValue, "space": space.rawValue, "to": Event.placement(placement),
            ])
        case let .moveToToday(id, space, index): Event(kind: "tabMovedToToday", payload: [
                "id": id.rawValue, "space": space.rawValue, "index": index,
            ])
        case let .moveToSpace(id, space): Event(kind: "tabMovedToSpace", payload: [
                "id": id.rawValue, "space": space.rawValue,
            ])
        }
    }
}

nonisolated extension FolderAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .create(folder, space, at): Event(kind: "folderCreated", payload: [
                "folder": Event.model(folder), "space": space.rawValue, "at": Event.placement(at),
            ])
        case let .rename(id, name): Event(kind: "folderRenamed", payload: [
                "id": id.rawValue, "name": name,
            ])
        case let .toggle(id): Event(kind: "folderToggled", payload: ["id": id.rawValue])
        case let .delete(id, at): Event(kind: "folderDeleted", payload: [
                "id": id.rawValue, "at": Event.date(at),
            ])
        case let .move(id, space, placement): Event(kind: "folderMoved", payload: [
                "id": id.rawValue, "space": space.rawValue, "to": Event.placement(placement),
            ])
        }
    }
}

nonisolated extension ArchiveAction {
    var event: ActionEvent {
        typealias Event = ActionEvent
        return switch self {
        case let .archive(id, at): Event(kind: "tabArchived", payload: [
                "id": id.rawValue, "at": Event.date(at),
            ])
        case let .restore(id, at): Event(kind: "tabRestored", payload: [
                "id": id.rawValue, "at": Event.date(at),
            ])
        case let .remove(id): Event(kind: "archivedRemoved", payload: ["id": id.rawValue])
        case let .tick(at, live, playing, holding, constrained, strain): Event(
                kind: "minuteTicked",
                payload: [
                    "at": Event.date(at), "live": Event.ids(live), "playing": Event.ids(playing),
                    "holding": Event.ids(holding), "constrained": constrained,
                    "shortage": strain.shortage.rawValue, "heavy": Event.ids(strain.heavy),
                    "huge": Event.ids(strain.huge), "away": strain.away,
                ]
            )
        }
    }
}
