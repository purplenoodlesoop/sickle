import os
@testable import Sickle
import XCTest
import XPC

/// XPC ends the whole process where a session is let go without a cancel, so a fault here is a
/// crash of the tests.
@MainActor
final class ConnectionTests: XCTestCase {
    private struct Word: Codable {
        var text: String
    }

    private nonisolated static func listener() -> XPCListener {
        XPCListener { request in
            request.accept { (word: Word) -> Word? in
                Word(text: word.text + "!")
            }
        }
    }

    private func answer(_ connection: Connection, _ text: String) async -> String? {
        let word: Word? = await withCheckedContinuation { answered in
            connection.send(Word(text: text)) { answered.resume(returning: $0) }
        }
        return word?.text
    }

    func testTwoQuestionsAtOnceShareOneConnection() async throws {
        let listener = Self.listener()
        defer { listener.cancel() }
        let endpoint = listener.endpoint
        let opened = OSAllocatedUnfairLock(initialState: 0)
        let connections = Connections<String> { _, _ in
            opened.withLock { $0 += 1 }
            try await Task.sleep(for: .milliseconds(100))
            return try Connection(XPCSession(endpoint: endpoint, options: .inactive))
        }
        async let one = connections.to("app")
        async let two = connections.to("app")
        let (first, second) = try await (one, two)
        XCTAssertTrue(first === second)
        XCTAssertEqual(opened.withLock { $0 }, 1)
        let word = await answer(first, "hello")
        XCTAssertEqual(word, "hello!")
        connections.end()
    }

    func testAConnectionThatIsLetGoIsCancelledFirst() async throws {
        let listener = Self.listener()
        defer { listener.cancel() }
        let ended = expectation(description: "ended")
        var connection: Connection? = try Connection(
            XPCSession(endpoint: listener.endpoint, options: .inactive)
        ) { ended.fulfill() }
        XCTAssertNotNil(connection)
        connection = nil
        await fulfillment(of: [ended], timeout: 5)
    }

    func testAQuestionAfterTheEndHasNoAnswer() async throws {
        let listener = Self.listener()
        defer { listener.cancel() }
        let connection = try Connection(
            XPCSession(endpoint: listener.endpoint, options: .inactive)
        )
        connection.end()
        connection.end()
        let word = await answer(connection, "late")
        XCTAssertNil(word)
    }

    /// Whoever waits is not left waiting, as when an app takes too long.
    func testAQuestionThatIsOpenEndsWithTheConnection() async throws {
        let asked = expectation(description: "asked")
        let hold = DispatchSemaphore(value: 0)
        let listener = XPCListener { request in
            request.accept { (_: Word) -> Word? in
                asked.fulfill()
                hold.wait()
                return nil
            }
        }
        defer { listener.cancel() }
        defer { hold.signal() }
        let connection = try Connection(
            XPCSession(endpoint: listener.endpoint, options: .inactive)
        )
        let answered = expectation(description: "answered")
        connection.send(Word(text: "slow")) { (word: Word?) in
            XCTAssertNil(word)
            answered.fulfill()
        }
        await fulfillment(of: [asked], timeout: 5)
        connection.end()
        await fulfillment(of: [answered], timeout: 5)
    }

    func testAnAppThatFailedToStartIsTriedAgain() async throws {
        let listener = Self.listener()
        defer { listener.cancel() }
        let endpoint = listener.endpoint
        let tries = OSAllocatedUnfairLock(initialState: 0)
        let connections = Connections<String> { _, _ in
            if tries.withLock({ $0 += 1; return $0 }) == 1 { throw CancellationError() }
            return try Connection(XPCSession(endpoint: endpoint, options: .inactive))
        }
        let first = try? await connections.to("app")
        XCTAssertNil(first)
        let second = try await connections.to("app")
        let word = await answer(second, "again")
        XCTAssertEqual(word, "again!")
        connections.end()
    }
}
