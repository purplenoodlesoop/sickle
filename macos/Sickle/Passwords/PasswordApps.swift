import ExtensionFoundation
import Foundation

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
    private let running = Connections<AppExtensionIdentity> { app, ended in
        // Nobody else holds it, and its end is asked for once.
        nonisolated(unsafe) let process = try await PasswordApps.launch(app, ended: ended)
        return try Connection(process.makeXPCSession()) { process.invalidate() }
    }

    private static let patience = Duration.seconds(3)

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
        running.end()
    }

    private func ask(
        _ app: AppExtensionIdentity,
        _ question: PasswordQuestion,
        patience: Duration?
    ) async -> PasswordAnswer? {
        guard let connection = try? await running.to(app) else { return nil }
        let deadline = patience.map { patience in
            Task {
                try await Task.sleep(for: patience)
                running.end(app)
            }
        }
        defer { deadline?.cancel() }
        return await withCheckedContinuation { answered in
            connection.send(question) { answered.resume(returning: $0) }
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
}
