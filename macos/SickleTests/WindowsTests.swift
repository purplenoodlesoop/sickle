@testable import Sickle
import XCTest

final class WindowsTests: XCTestCase {
    func testAnEmptySpaceLeftOpenOpensNoSecondWindow() {
        let state = state([filled("a"), Space(id: "b", name: "B")], open: ["a", "b"], active: "b")
        XCTAssertEqual(state.restoredSpaces, ["a"])
    }

    func testTwoWindowsComeBack() {
        let state = state([filled("a"), filled("b")], open: ["b", "a", "b"], active: "a")
        XCTAssertEqual(state.restoredSpaces, ["b", "a"])
    }

    func testTheOneWindowOfAnEmptySpaceComesBack() {
        let state = state([filled("a"), Space(id: "b", name: "B")], open: ["b"], active: "b")
        XCTAssertEqual(state.restoredSpaces, ["b"])
    }

    func testOfSeveralEmptySpacesTheActiveOneComesBack() {
        let spaces = ["a", "b"].map { Space(id: SpaceID(rawValue: $0), name: $0) }
        XCTAssertEqual(state(spaces, open: ["a", "b"], active: "b").restoredSpaces, ["b"])
    }

    func testASpaceThatShowsAFavoriteIsNotEmpty() {
        var favored = Space(id: "b", name: "B")
        favored.selected = "favorite"
        var state = state([filled("a"), favored], open: ["a", "b"], active: "a")
        state.favorites = [tab("favorite")]
        XCTAssertEqual(state.restoredSpaces, ["a", "b"])
    }

    func testASpaceThatIsArchivedOrGoneHasNoWindow() {
        var archived = filled("old")
        archived.archived = true
        let state = state([archived, filled("a")], open: ["old", "gone"], active: "old")
        XCTAssertEqual(state.restoredSpaces, ["a"])
        XCTAssertFalse(state.isShowable("old"))
        XCTAssertFalse(state.isShowable("gone"))
        XCTAssertTrue(state.isShowable("a"))
    }

    func testAWindowThatLostItsSpaceGoesToOneWithoutAWindow() {
        let spaces = [filled("a"), filled("b"), filled("c")]
        let state = state(spaces, open: ["a", "c"], active: nil)
        XCTAssertEqual(state.successor(besides: ["gone"]), "a")
        XCTAssertEqual(state.successor(besides: ["gone", "a"]), "c")
        XCTAssertNil(state.successor(besides: ["gone", "a", "b", "c"]))
    }

    private func tab(_ id: TabID) -> Tab {
        Tab(id: id, url: URL(filePath: "/"), at: Date(timeIntervalSince1970: 0))
    }

    private func filled(_ id: SpaceID) -> Space {
        var space = Space(id: id, name: id.rawValue)
        space.today = [.tab(tab(TabID(rawValue: "tab-" + id.rawValue)))]
        return space
    }

    private func state(_ spaces: [Space], open: [SpaceID], active: SpaceID?) -> State {
        var state = State.empty
        state.spaces = spaces
        state.session = Session(openSpaces: open, activeSpace: active)
        return state
    }
}

extension SpaceID: @retroactive ExpressibleByStringLiteral {
    public init(stringLiteral text: String) { self.init(rawValue: text) }
}

extension TabID: @retroactive ExpressibleByStringLiteral {
    public init(stringLiteral text: String) { self.init(rawValue: text) }
}
