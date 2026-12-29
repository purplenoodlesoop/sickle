import FlutterMacOS
import Foundation

/// The channel to Sickle's Dart core. Actions go out in order, each numbered, once the
/// core has said it is listening and has opened the profile; the core answers each with
/// the concerns it changed and the number it has reached, and sends the commands a page
/// must carry out. Anything sent before the core is ready waits in line.
@MainActor
final class CoreLink: CoreHost {
    private let events: CoreEvents
    private let directory: String
    private var listening = false
    private var sending = false
    private var queue: [(sequence: Int64, json: String)] = []
    private var next: Int64 = 1
    private var applied: Int64 = 0
    private var facts: String?
    private var stood: WindowStanding?
    private var waiters: [(sequence: Int64, resume: CheckedContinuation<Void, Never>)] = []
    var updated: (Int64, [CoreChange]) -> Void = { _, _ in }
    var commanded: (Effect) -> Void = { _ in }
    var standingNow: () -> WindowStanding? = { nil }

    init(directory: URL) {
        self.directory = directory.path
        events = CoreEvents(binaryMessenger: FlutterHost.shared.messenger)
        CoreHostSetup.setUp(binaryMessenger: FlutterHost.shared.messenger, api: self)
    }

    @discardableResult
    func send(_ event: ActionEvent) -> Int64 {
        let sequence = next
        next += 1
        queue.append((sequence, event.json))
        pump()
        return sequence
    }

    /// Returns once the core has applied the action with this number and Swift's copy
    /// shows it.
    func reached(_ sequence: Int64) async {
        guard applied < sequence else { return }
        await withCheckedContinuation { waiters.append((sequence, $0)) }
    }

    /// Asks the core to write the profile now and calls back when it has, on the main
    /// thread without going through Swift's main-queue scheduling, so it still answers
    /// while AppKit waits for a quit in its modal run loop mode.
    func flush(then done: @escaping () -> Void) {
        let channel = FlutterBasicMessageChannel(
            name: "dev.flutter.pigeon.shell.CoreEvents.flush",
            binaryMessenger: FlutterHost.shared.messenger,
            codec: SidebarPigeonCodec.shared
        )
        channel.sendMessage(nil) { _ in done() }
    }

    /// Sends the latest native facts, once the core is listening.
    func report(facts json: String) {
        facts = json
        guard listening else { return }
        Task { try? await events.facts(json: json) }
    }

    /// Says how the windows stand now, once the core is listening.
    func report(standing: WindowStanding) {
        stood = standing
        guard listening else { return }
        Task { try? await events.stands(standing: standing) }
    }

    private func pump() {
        guard listening, !sending else { return }
        sending = true
        Task {
            while !queue.isEmpty {
                let item = queue.removeFirst()
                try? await events.send(sequence: item.sequence, event: item.json)
            }
            sending = false
        }
    }

    func ready() throws {
        guard !listening else { return }
        Task {
            try? await events.openProfile(directory: directory)
            listening = true
            if let facts { try? await events.facts(json: facts) }
            if let stood { try? await events.stands(standing: stood) }
            pump()
        }
    }

    func update(sequence: Int64, changes: [CoreChange]) throws {
        updated(sequence, changes)
        applied = max(applied, sequence)
        let done = waiters.filter { $0.sequence <= applied }
        waiters.removeAll { $0.sequence <= applied }
        done.forEach { $0.resume.resume() }
    }

    func navigate(tab: String, url: String) throws {
        guard let address = URL(string: url) else { return }
        commanded(.navigate(TabID(rawValue: tab), to: address))
    }

    func recreate(tab: String) throws {
        commanded(.recreate(TabID(rawValue: tab)))
    }

    /// A second in which the Flutter views dropped or drew slow frames, logged in the
    /// clear under the performance category beside the main-thread stalls.
    func framesJanked(line: String) throws {
        let hop = Int(FrameTiming.takeWorstHop() * 1000)
        StallWatch.log.notice("frames \(line, privacy: .public) mainHop=\(hop)ms")
    }

    func standing() throws -> WindowStanding {
        guard let now = standingNow() else {
            throw PigeonError(code: "early", message: "Sickle is still starting", details: nil)
        }
        return now
    }

    func reblock(tab: String?) throws {
        commanded(.reblock(tab.map(TabID.init(rawValue:))))
    }
}
