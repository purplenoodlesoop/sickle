import Foundation

/// Swift's read-only copy of the state Sickle's Dart core owns. It opens with the
/// profile as saved, so windows come up at once; every change goes to the core as an
/// event, and the core's answer replaces the concerns it changed. Pages are loaded and
/// unloaded to follow the core's list before the windows are told, and the core alone
/// writes the profile.
@MainActor
final class AppStore {
    private(set) var state: State
    private let profile: Profile
    private let link: CoreLink
    private var listeners: [UUID: (State, State) -> Void] = [:]
    private var loaded: Set<TabID> = []
    private var heard = false
    private var firstHeard: [() -> Void] = []
    var effects: ([Effect]) -> Void = { _ in }
    var standing: () -> WindowStanding? {
        get { link.standingNow }
        set { link.standingNow = newValue }
    }

    init(profile: Profile) {
        self.profile = profile
        state = profile.isEmpty ? .empty : profile.load()
        heard = !profile.isEmpty
        link = CoreLink(directory: profile.directory)
        link.updated = { [weak self] sequence, changes in self?.apply(sequence, changes) }
        link.commanded = { [weak self] effect in self?.effects([effect]) }
    }

    /// Runs the given work once a state exists: at once for a saved profile, after the
    /// core's first answer for a new one.
    func whenReady(_ work: @escaping () -> Void) {
        heard ? work() : firstHeard.append(work)
    }

    func dispatch(_ action: Action) {
        if case let .archive(.tick(_, live, _, _, _, _)) = action {
            loaded.formUnion(live)
        }
        link.send(action.event)
    }

    func dispatch(_ actions: [Action]) {
        actions.forEach(dispatch)
    }

    /// Sends the action and returns once Swift's copy shows its result.
    func send(_ action: Action) async {
        await link.reached(link.send(action.event))
    }

    /// Hands over the new shortcuts whenever they change.
    func observeShortcuts(_ listener: @escaping ([String: KeyCombo]) -> Void) {
        observe { previous, state in
            if state.shortcuts != previous.shortcuts { listener(state.shortcuts) }
        }
    }

    /// The listener is given the state as it was, then as it is.
    @discardableResult
    func observe(_ listener: @escaping (State, State) -> Void) -> UUID {
        let token = UUID()
        listeners[token] = listener
        return token
    }

    func forget(_ token: UUID) {
        listeners[token] = nil
    }

    /// Asks the core to write everything now, as on quit, and calls back when it has.
    func report(facts json: String) {
        link.report(facts: json)
    }

    func report(standing: WindowStanding) {
        link.report(standing: standing)
    }

    func flush(then done: @escaping () -> Void) {
        link.flush(then: done)
    }

    func apply(_: Int64, _ changes: [CoreChange]) {
        let previous = state
        var next = state
        var pages: Set<TabID>?
        for change in changes {
            let data = Data(change.json.utf8)
            switch change.concern {
            case "loaded": pages = Set(decode([String].self, data)?.map(TabID.init) ?? [])
            case "spaces": next.spaces = decode([Space].self, data) ?? next.spaces
            case "favorites": next.favorites = decode([Tab].self, data) ?? next.favorites
            case "archive": next.archive = decode([ArchivedTab].self, data) ?? next.archive
            case "history": next.history = decode([HistoryEntry].self, data) ?? next.history
            case "settings": next.settings = decode(Settings.self, data) ?? next.settings
            case "session": next.session = decode(Session.self, data) ?? next.session
            case "shortcuts": next.shortcuts = decode([String: KeyCombo].self, data)
                ?? next.shortcuts
            case "rules": next.rules = decode([Rule].self, data) ?? next.rules
            default: break
            }
        }
        state = next
        if let pages {
            let unload = loaded.subtracting(pages).ordered.map(Effect.unload)
            let load = pages.subtracting(loaded).ordered.map(Effect.load)
            loaded = pages
            if !(unload + load).isEmpty { effects(unload + load) }
        }
        if !heard {
            heard = true
            firstHeard.forEach { $0() }
            firstHeard = []
        }
        if state != previous {
            for listener in listeners.values {
                listener(previous, state)
            }
        }
    }

    private func decode<Value: Decodable>(_: Value.Type, _ data: Data) -> Value? {
        try? Profile.decoder.decode(Value.self, from: data)
    }
}
