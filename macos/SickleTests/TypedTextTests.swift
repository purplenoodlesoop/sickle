@testable import Sickle
import WebKit
import XCTest

/// Text that was typed keeps a page awake and an update waiting, and only while it is there.
@MainActor
final class TypedTextTests: XCTestCase {
    private var context: AppContext!
    private var host: TabHost!
    private var folder: URL!

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        context = AppContext(profile: Profile(directory: folder))
        host = context.registry.detached(url: URLGuess.blank)
        context.registry.hosts[host.id] = host
        host.webView.loadHTMLString("""
        <textarea id=chat rows=4 cols=40></textarea>
        <div id=rich contenteditable style="width:300px;height:60px"></div>
        <div id=note contenteditable style="width:300px;height:60px">as it was</div>
        <textarea id=code style="position:absolute;width:1px;height:1px"></textarea>
        <iframe id=inner srcdoc="<textarea id=chat rows=4 cols=40></textarea>"></iframe>
        """, baseURL: URL(string: "https://example.com/"))
        try await settle { !self.host.webView.isLoading && self.host.webView.url != URLGuess.blank }
    }

    override func tearDown() async throws {
        context.registry.hosts[host.id] = nil
        host.release()
        try? FileManager.default.removeItem(at: folder)
    }

    private func settle(_ done: () -> Bool) async throws {
        for _ in 0 ..< 200 where !done() {
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTAssertTrue(done())
    }

    private func run(_ script: String) async throws {
        _ = try await host.webView.callAsyncJavaScript(script, contentWorld: .page)
    }

    private func type(_ text: String, into id: String, of document: String = "document")
        async throws
    {
        try await run("""
        const page = \(document);
        page.getElementById('\(id)').focus();
        page.execCommand('insertText', false, '\(text)');
        """)
    }

    private func assertHeld(_ held: Bool, line: UInt = #line) async throws {
        try await settle { self.context.standing.typedPages == (held ? 1 : 0) }
        XCTAssertEqual(context.registry.busy.count, held ? 1 : 0, line: line)
    }

    /// The page clears its field itself, and no form is ever submitted.
    func testAMessageThatWasSentNoLongerCounts() async throws {
        for field in ["chat", "rich"] {
            try await type("hello", into: field)
            try await assertHeld(true)
            try await run("""
            const field = document.getElementById('\(field)');
            if ('value' in field) field.value = ''; else field.innerHTML = '<br>';
            field.dispatchEvent(new KeyboardEvent('keyup', { key: 'Enter', bubbles: true }));
            """)
            try await assertHeld(false)
        }
    }

    func testTextThatIsStillThereCounts() async throws {
        try await type("draft", into: "chat")
        try await assertHeld(true)
        try await run("document.dispatchEvent(new Event('visibilitychange'))")
        try await Task.sleep(for: .seconds(2))
        try await assertHeld(true)
    }

    func testAFieldSetBackToWhatItHeldNoLongerCounts() async throws {
        try await type("more ", into: "note")
        try await assertHeld(true)
        try await run("""
        document.getElementById('note').textContent = 'as it was';
        document.dispatchEvent(new MouseEvent('click'));
        """)
        try await assertHeld(false)
    }

    /// Editors of code type into a field of one point and keep the text elsewhere.
    func testAnEditorWithAHiddenFieldCountsThoughItsFieldIsEmpty() async throws {
        try await type("let x", into: "code")
        try await assertHeld(true)
        try await run("""
        document.getElementById('code').value = '';
        document.dispatchEvent(new KeyboardEvent('keyup'));
        """)
        try await Task.sleep(for: .seconds(2))
        try await assertHeld(true)
    }

    func testAnEmptyFrameDoesNotHideWhatAnotherHolds() async throws {
        let inner = "document.getElementById('inner').contentDocument"
        try await type("draft", into: "chat")
        try await type("aside", into: "chat", of: inner)
        try await run("""
        const page = \(inner);
        page.getElementById('chat').value = '';
        page.dispatchEvent(new KeyboardEvent('keyup'));
        """)
        try await Task.sleep(for: .seconds(2))
        try await assertHeld(true)
    }
}
