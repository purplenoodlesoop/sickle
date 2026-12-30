import Foundation
@testable import Sickle
import XCTest

/// Every action Swift sends the Dart core, as the core's decoder expects it. The fixture
/// is shared with shell/test/core_event_test.dart, which decodes and applies each event;
/// after an intended change the failure carries the new events to put in the fixture.
final class ActionEventTests: XCTestCase {
    private static let fixture = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "shell/test/fixtures/events.json")

    private static let at = Date(timeIntervalSince1970: 1_000_000)
    private static let space = SpaceID(rawValue: "space")
    private static let tab = TabID(rawValue: "tab")
    private static let other = TabID(rawValue: "other")
    private static let folder = FolderID(rawValue: "folder")
    private static let url = URL(string: "https://example.com/")!

    static var actions: [Action] {
        let open = Tab(id: tab, url: url, title: "Example", at: at)
        let root = Placement(slot: .root, index: 0)
        let inFolder = Placement(slot: .folder(folder), index: 1)
        let tabs: [TabAction] = [
            .open(open, in: space, select: true), .select(tab, at: at),
            .close(tab, at: at, live: [tab, other]), .togglePin(tab),
            .toggleFavorite(tab, into: space), .remove(tab),
            .navigated(tab, url: url, title: "T"), .titled(tab, "T"), .scrolled(tab, 12.5),
            .rename(tab, "Name"), .setEmoji(tab, nil), .icon(tab, url), .pin(tab), .unpin(tab),
            .favorite(tab), .reorderFavorite(tab, to: 2), .unfavorite(tab, into: space),
            .resetHome(tab), .setHome(tab), .move(tab, in: space, to: inFolder),
            .moveToToday(tab, in: space, index: 1), .moveToSpace(tab, space),
        ]
        let folders: [FolderAction] = [
            .create(Folder(id: folder, name: "F", items: [.tab(open)]), in: space, at: root),
            .rename(folder, "G"), .toggle(folder), .delete(folder, at: at),
            .move(folder, in: space, to: root),
        ]
        let archive: [ArchiveAction] = [
            .archive(tab, at: at), .restore(tab, at: at), .remove(tab),
            .tick(
                at: at, live: [tab], playing: [other], holding: [], constrained: true,
                strain: Strain(shortage: .warned, heavy: [tab], away: true)
            ),
        ]
        let spaces: [SpaceAction] = [
            .create(Space(id: space, name: "S")), .rename(space, "S2"), .setIcon(space, "star"),
            .reorder([space]), .archive(space), .restore(space),
            .setArchiveInterval(space, .week), .setSidebarWidth(space, 300),
            .setPeek(space, .all), .setTheme(space, .standard), .show(space), .hide(space),
            .activate(space), .replace(space, with: space), .remove(space),
        ]
        let settings: [SettingsAction] = [
            .set(.standard), .bind(action: "newTab", KeyCombo("t", command: true)),
            .externalLinks(.mainWindow), .rulesWithinSpace(true),
            .autoplay(host: "a.example", allowed: true),
            .pictureInPicture(host: "a.example", enabled: false), .blockingPaused(true),
            .blocking(host: "a.example", enabled: false),
            .capture(host: "a.example", kind: .camera, granted: true),
            .forgetCapture(host: "a.example", kind: .camera),
            .appLink(host: "a.example", scheme: "zoommtg"), .zoom(host: "a.example", level: 1.25),
        ]
        let rule = Rule(
            id: RuleID(rawValue: "rule"),
            match: RuleMatch(domain: "github.com", pattern: nil, sourceApp: nil),
            target: RuleTarget(space: space, folder: nil, tier: .today, littleWindow: false)
        )
        let splits: [SplitAction] = [
            .create(tab, with: other), .add(other, to: tab), .pop(other), .focus(tab, at: at),
            .setLayout(tab, .grid), .setFractions(tab, [0.4, 0.6]), .fromFolder(folder),
            .toFolder(tab),
        ]
        return tabs.map(Action.tab) + folders.map(Action.folder) + archive.map(Action.archive)
            + spaces.map(Action.space)
            + [.history(.visited(url, title: "T", at: at)), .history(.clear)]
            + settings.map(Action.settings)
            + [.rules(.save(rule)), .rules(.delete(rule.id)), .rules(.move(rule.id, to: 0))]
            + splits.map(Action.split)
    }

    private func shapes(_ events: [[String: Any]]) -> [String] {
        events.map { event in
            let payload = event["payload"] as? [String: Any] ?? [:]
            return "\(event["kind"] ?? "") \(payload.keys.sorted().joined(separator: ","))"
        }
    }

    func testEveryActionMatchesTheEventsTheCoreDecodes() throws {
        let events = Self.actions.map { action -> [String: Any] in
            let json = Data(action.event.json.utf8)
            return (try? JSONSerialization.jsonObject(with: json)) as? [String: Any] ?? [:]
        }
        let fixture = try JSONSerialization.jsonObject(with: Data(contentsOf: Self.fixture))
        if shapes(events) != shapes(fixture as? [[String: Any]] ?? []) {
            let data = try JSONSerialization.data(
                withJSONObject: events, options: [.prettyPrinted, .sortedKeys]
            )
            XCTFail("The events changed:\n" + (String(data: data, encoding: .utf8) ?? ""))
        }
        XCTAssertEqual(Set(events.compactMap { $0["kind"] as? String }).count, 71)
    }
}
