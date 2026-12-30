import ExtensionFoundation
import Foundation
import XPC

nonisolated struct PasswordOffer {
    var app: AppExtensionIdentity
    var id: String
    var username: String
    /// Only where the app offers the user name more than once.
    var name: String?
}

/// The applications that offer passwords to Sickle. Each runs only while something is asked of it.
final class PasswordApps {
    private var monitor: AppExtensionPoint.Monitor?
    private var running: [AppExtensionIdentity: Connection] = [:]
    private static let patience = Duration.seconds(3)

    private struct Connection {
        var process: AppExtensionProcess
        var session: XPCSession
    }

    func start() {
        Task { monitor = try? await AppExtensionPoint.Monitor(appExtensionPoint: .passwords) }
    }

    /// Applications that could offer passwords and that nobody has allowed or refused yet.
    var unasked: Int { monitor?.state.unapprovedCount ?? 0 }

    func offers(on page: String) async -> [PasswordOffer] {
        let asked = PasswordQuestion(page: page)
        return await withTaskGroup(of: [PasswordOffer].self) { group in
            let apps = Self.oneOfEach(
                monitor?.identities ?? [],
                bundle: \.bundleIdentifier,
                place: String.init(describing:)
            )
            for app in apps {
                group.addTask {
                    let answer = await self.ask(app, asked, patience: Self.patience)
                    return (answer?.offers ?? []).map {
                        PasswordOffer(
                            app: app, id: $0.id, username: $0.username, name: answer?.telling($0)
                        )
                    }
                }
            }
            var offers: [PasswordOffer] = []
            for await more in group {
                offers += more
            }
            return offers
        }
    }

    /// macOS may know several copies of one app, such as one that was only built. The one in a
    /// folder for applications answers for all of them; only its description tells where one lies.
    nonisolated static func oneOfEach<App>(
        _ apps: [App], bundle: (App) -> String, place: (App) -> String
    ) -> [App] {
        let installed = apps.filter { place($0).contains("/Applications/") }
        let copies = Dictionary(grouping: installed + apps, by: bundle)
        return copies.sorted { $0.key < $1.key }.compactMap(\.value.first)
    }

    /// Waits as long as the owner takes to unlock it.
    func login(_ offer: PasswordOffer, on page: String) async -> PasswordLogin? {
        await ask(offer.app, PasswordQuestion(page: page, pick: offer.id), patience: nil)?.login
    }

    func rest() {
        let ending = running.values
        running = [:]
        for connection in ending {
            connection.session.cancel(reason: "done")
            connection.process.invalidate()
        }
    }

    private func ask(
        _ app: AppExtensionIdentity,
        _ question: PasswordQuestion,
        patience: Duration?
    ) async -> PasswordAnswer? {
        guard let connection = try? await connection(to: app) else { return nil }
        let session = connection.session
        let deadline = patience.map { patience in
            Task {
                try await Task.sleep(for: patience)
                session.cancel(reason: "no answer")
                running[app] = nil
            }
        }
        defer { deadline?.cancel() }
        return await withCheckedContinuation { answered in
            do {
                try session.send(question) { (result: Result<PasswordAnswer, any Error>) in
                    answered.resume(returning: try? result.get())
                }
            } catch {
                answered.resume(returning: nil)
            }
        }
    }

    private nonisolated static func launch(
        _ app: AppExtensionIdentity,
        ended: @escaping @Sendable () -> Void
    ) async throws -> AppExtensionProcess {
        try await AppExtensionProcess(
            configuration: .init(appExtensionIdentity: app, onInterruption: ended)
        )
    }

    private func connection(to app: AppExtensionIdentity) async throws -> Connection {
        if let open = running[app] { return open }
        let process = try await Self.launch(app) { [weak self] in
            Task { @MainActor in self?.running[app] = nil }
        }
        let session = try process.makeXPCSession()
        try session.activate()
        let connection = Connection(process: process, session: session)
        running[app] = connection
        return connection
    }
}
