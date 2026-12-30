import Foundation
import os
import XPC

/// A session with another process. XPC ends the whole of Sickle when a session goes that nobody
/// has cancelled, and when something is sent through one that somebody has, so both stand here.
/// It says nothing to a question that is open when the session is cancelled, which is answered
/// here too.
final nonisolated class Connection: Sendable {
    private struct Open {
        var waiting: [UUID: @Sendable () -> Void] = [:]
    }

    private let session: XPCSession
    /// Nothing once it has ended.
    private let open = OSAllocatedUnfairLock<Open?>(initialState: Open())
    private let ended: @Sendable () -> Void

    init(_ session: XPCSession, ended: @escaping @Sendable () -> Void = {}) throws {
        self.session = session
        self.ended = ended
        try session.activate()
    }

    deinit { end() }

    func end() {
        let last = open.withLock { open in
            defer { open = nil }
            if open != nil { session.cancel(reason: "done") }
            return open
        }
        guard let last else { return }
        last.waiting.values.forEach { $0() }
        ended()
    }

    /// Answers once, and with nothing where the other side does not or has gone.
    func send<Answer: Decodable>(
        _ question: some Encodable, answered: @escaping @Sendable (Answer?) -> Void
    ) {
        let id = UUID()
        let isSent = open.withLockUnchecked { open in
            guard open != nil else { return false }
            let reply = { @Sendable [weak self] (result: Result<Answer, any Error>) in
                if self?.isWaiting(id) == true { answered(try? result.get()) }
            }
            let sent: Void? = try? session.send(question, replyHandler: reply)
            guard sent != nil else { return false }
            open?.waiting[id] = { answered(nil) }
            return true
        }
        if !isSent { answered(nil) }
    }

    /// Whoever takes a question off the list answers it.
    private func isWaiting(_ id: UUID) -> Bool {
        open.withLock { $0?.waiting.removeValue(forKey: id) != nil }
    }
}

/// One connection to each app, however many ask for it at the same time.
final class Connections<App: Hashable & Sendable> {
    typealias Open = (App, _ ended: @escaping @Sendable () -> Void) async throws -> Connection

    private struct Opening {
        let id: UUID
        let connection: Task<Connection, any Error>
    }

    private let open: Open
    private var openings: [App: Opening] = [:]

    init(open: @escaping Open) {
        self.open = open
    }

    func to(_ app: App) async throws -> Connection {
        if let opening = openings[app] { return try await opening.connection.value }
        let open = open
        let id = UUID()
        let opening = Opening(id: id, connection: Task { [weak self] in
            try await open(app) {
                Task { @MainActor in
                    if self?.openings[app]?.id == id { self?.end(app) }
                }
            }
        })
        openings[app] = opening
        do {
            return try await opening.connection.value
        } catch {
            if openings[app]?.id == id { openings[app] = nil }
            throw error
        }
    }

    func end(_ app: App) {
        guard let opening = openings.removeValue(forKey: app) else { return }
        Task { try? await opening.connection.value.end() }
    }

    func end() {
        openings.keys.forEach(end)
    }
}
