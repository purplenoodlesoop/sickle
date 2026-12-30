import AppKit
@testable import Sickle
import WebKit
import XCTest

final class SignInPlaceTests: XCTestCase {
    private func place(
        _ scheme: String, _ host: String, port: Int = 0, page: String,
        trusted: @escaping (String) -> Bool = { _ in true }
    ) -> String? {
        SignInPlace(
            scheme: scheme, host: host, port: port, page: URL(string: page), trusted: trusted
        )?.origin
    }

    func testAFrameHasItsOwnAddressAndOnlySecurePagesHaveOne() {
        XCTAssertEqual(
            place("https", "id.example.net", page: "https://shop.example.org/cart"),
            "https://id.example.net"
        )
        XCTAssertEqual(
            place("https", "example.org", port: 8443, page: "https://example.org:8443/"),
            "https://example.org:8443"
        )
        XCTAssertNil(place("http", "example.org", page: "http://example.org/"))
        XCTAssertNil(place("https", "id.example.net", page: "http://shop.example.org/"))
        XCTAssertNil(place("", "", page: "https://example.org/"))
        XCTAssertNil(place("https", "example.org", page: "https://example.org/") { _ in false })
        XCTAssertNil(place("https", "id.example.net", page: "https://broken.example/") {
            $0 != "broken.example"
        })
    }

    func testTheClickSaysWhereAFramesFieldIs() throws {
        let body: [String: Any] = [
            "at": "one", "rect": [10.0, 20, 200, 30], "pointer": [30.0, 35], "password": true,
        ]
        let field = try XCTUnwrap(SignInField(body))
        XCTAssertEqual(
            field.placed(clicked: CGPoint(x: 360, y: 270), scale: 2, inMainFrame: false),
            CGRect(x: 320, y: 240, width: 400, height: 60)
        )
        XCTAssertNil(field.placed(clicked: nil, scale: 1, inMainFrame: false))
        XCTAssertEqual(field.placed(clicked: nil, scale: 1, inMainFrame: true), field.frame)
        XCTAssertNil(SignInField(["at": "one", "rect": [Double.nan, 0, 1, 1]]))
    }
}

final class PasswordAppsTests: XCTestCase {
    func testAnAppWithSeveralCopiesIsAskedOnceAndTheInstalledOneAnswers() {
        let apps = [
            ("example.vault", "file:///private/tmp/build/Vault.app"),
            ("example.keys", "file:///private/tmp/build/Keys.app"),
            ("example.vault", "file:///Applications/Vault.app"),
        ]
        let asked = PasswordApps.oneOfEach(apps, bundle: \.0, place: \.1).map(\.1)
        XCTAssertEqual(
            asked, ["file:///private/tmp/build/Keys.app", "file:///Applications/Vault.app"]
        )
    }

    func testANameIsShownOnlyWhereTheUserNameRepeats() throws {
        let said = """
        {"offers": [{"id": "1", "username": "ann", "name": "Work"},
                    {"id": "2", "username": "ann", "name": "Home"},
                    {"id": "3", "username": "ben", "name": "Shop"},
                    {"id": "4", "username": "ann"}]}
        """
        let answer = try JSONDecoder().decode(PasswordAnswer.self, from: Data(said.utf8))
        XCTAssertEqual(answer.offers?.map(answer.telling), ["Work", "Home", nil, nil])
    }
}

/// The script against a real page, clicked with real events in a window that is off the screen.
@MainActor
final class SignInScriptTests: XCTestCase, WKNavigationDelegate, WKScriptMessageHandler {
    private var page: PageView!
    private var panel: NSPanel!
    private var loaded: XCTestExpectation?
    private var said: XCTestExpectation?
    private var messages: [[String: Any]] = []

    private static let site = "https://login.example.org"

    /// Keeps what the page believes each field to hold, as React does, and what it was told.
    private static let believing = """
    <script>
      window.believed = {};
      for (const field of document.querySelectorAll('input')) {
        const own = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value');
        let last = field.value;
        Object.defineProperty(field, 'value', {
          configurable: true, get() { return own.get.call(this) },
          set(value) { last = value; own.set.call(this, value) },
        });
        field.addEventListener('input', () => {
          const now = own.get.call(field);
          if (now !== last) { last = now; window.believed[field.id] = now }
        });
      }
    </script>
    """

    func userContentController(
        _: WKUserContentController, didReceive message: WKScriptMessage
    ) {
        guard let body = message.body as? [String: Any], body["at"] != nil else { return }
        messages.append(body)
        said?.fulfill()
        said = nil
    }

    func webView(_: WKWebView, didFinish _: WKNavigation!) { loaded?.fulfill() }

    private func open(_ html: String, at site: String = site) async {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let controller = configuration.userContentController
        controller.addUserScript(
            PageScripts.script(SignInScript.source, at: .atDocumentStart, mainFrameOnly: false)
        )
        controller.add(self, contentWorld: PageScripts.world, name: SignInScript.handler)
        let frame = NSRect(x: -4000, y: -4000, width: 600, height: 500)
        page = PageView(
            frame: NSRect(origin: .zero, size: frame.size),
            configuration: configuration
        )
        page.navigationDelegate = self
        panel = NSPanel(
            contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered,
            defer: false
        )
        panel.contentView = page
        panel.orderFrontRegardless()
        let loaded = expectation(description: "loaded")
        self.loaded = loaded
        messages = []
        page.loadHTMLString(
            "<style>input { display: block; width: 200px; height: 20px; margin: 10px }</style>"
                + html + Self.believing,
            baseURL: URL(string: site)
        )
        await fulfillment(of: [loaded], timeout: 10)
    }

    override func tearDown() async throws {
        await MainActor.run {
            panel?.orderOut(nil)
            page?.configuration.userContentController.removeAllScriptMessageHandlers()
        }
    }

    private func run(_ script: String) async throws -> Any? {
        try await page.evaluateJavaScript(script, in: nil, contentWorld: .page)
    }

    /// Clicks the middle of a field, and gives back what the script said of it.
    private func click(_ id: String, answers: Bool = true) async throws -> [String: Any]? {
        let place = try await run("""
        (() => { const box = document.getElementById('\(id)').getBoundingClientRect();
          return [box.left + box.width / 2, box.top + box.height / 2] })()
        """) as? [Double]
        let at = try XCTUnwrap(place)
        let before = messages.count
        let said = expectation(description: "\(id) is a sign-in")
        said.isInverted = !answers
        self.said = said
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = try XCTUnwrap(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: at[0], y: page.bounds.height - at[1]),
                modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: panel.windowNumber, context: nil, eventNumber: 0, clickCount: 1,
                pressure: type == .leftMouseDown ? 1 : 0
            ))
            type == .leftMouseDown ? page.mouseDown(with: event) : page.mouseUp(with: event)
        }
        await fulfillment(of: [said], timeout: answers ? 10 : 1)
        self.said = nil
        return messages.count > before ? messages.last : nil
    }

    private func fill(
        _ message: [String: Any]?, origin: String = site, password: String? = "swordfish"
    ) async throws -> Bool {
        let token = try XCTUnwrap(message?["at"] as? String)
        return try await page.callAsyncJavaScript(
            SignInScript.fill,
            arguments: [
                "token": token, "origin": origin, "username": "ann",
                "password": password as Any? ?? NSNull(),
            ],
            in: nil, contentWorld: PageScripts.world
        ) as? Bool ?? false
    }

    private func values() async throws -> [String: String] {
        try await run("""
        Object.fromEntries([...document.querySelectorAll('input')].map((f) => [f.id, f.value]))
        """) as? [String: String] ?? [:]
    }

    func testAPageIsFilledInAsIfTypedAndSeesNothingBefore() async throws {
        await open("<form><input id=name type=email><input id=secret type=password></form>")
        let global = try await run(
            "[typeof globalThis.sickleSignIn, typeof window.webkit?.messageHandlers?.sickleSignIn]"
                + ".join()"
        ) as? String
        XCTAssertEqual(global, "undefined,undefined")
        let message = try await click("name")
        XCTAssertEqual(message?["password"] as? Bool, true)
        let before = try await values()
        XCTAssertEqual(before, ["name": "", "secret": ""])
        let filled = try await fill(message)
        XCTAssertTrue(filled)
        let believed = try await run("window.believed") as? [String: String]
        XCTAssertEqual(believed, ["name": "ann", "secret": "swordfish"])
        let again = try await fill(message)
        XCTAssertFalse(again)
    }

    func testAUserNameAloneOnTheFirstPageAndAPasswordOnTheSecond() async throws {
        await open("<form id=signin><input id=identifier type=text></form>")
        let first = try await click("identifier")
        XCTAssertEqual(first?["password"] as? Bool, false)
        let named = try await fill(first, password: nil)
        XCTAssertTrue(named)
        let name = try await values()
        XCTAssertEqual(name, ["identifier": "ann"])
        await open("<form><input id=secret type=password></form>")
        let second = try await click("secret")
        let filled = try await fill(second)
        XCTAssertTrue(filled)
        let secret = try await values()
        XCTAssertEqual(secret, ["secret": "swordfish"])
    }

    func testWhatIsNoSignInOrIsNotTheReadersDoingIsLeftAlone() async throws {
        await open("""
        <input id=search type=search><input id=news type=email>
        <form><input id=new type=password><input id=again type=password></form>
        <form><input id=chosen type=password autocomplete=new-password></form>
        <form><input id=secret type=password></form>
        <script>
          document.getElementById('secret').focus();
          document.getElementById('secret').click();
        </script>
        """)
        XCTAssertTrue(messages.isEmpty)
        for id in ["search", "news", "new", "chosen"] {
            let message = try await click(id, answers: false)
            XCTAssertNil(message, id)
        }
        await open("<form><input id=secret type=password></form>", at: "http://login.example.org")
        let insecure = try await click("secret", answers: false)
        XCTAssertNil(insecure)
    }

    func testFieldsThatCannotBeSeenStayEmpty() async throws {
        for hidden in [
            "opacity: 0", "opacity: 0.01", "visibility: hidden", "position: fixed; left: -900px",
            "position: absolute; top: 3000px", "width: 1px; height: 1px", "display: none",
        ] {
            await open("""
            <form><input id=trap type=text style="\(hidden)"><input id=secret type=password></form>
            """)
            let message = try await click("secret")
            let filled = try await fill(message)
            XCTAssertTrue(filled, hidden)
            let values = try await values()
            XCTAssertEqual(values, ["trap": "", "secret": "swordfish"], hidden)
        }
        await open("""
        <form><input id=name type=text><input id=secret type=password style="opacity: 0"></form>
        """)
        let message = try await click("name", answers: false)
        XCTAssertNil(message)
    }

    func testAFieldThatChangedSinceThePickIsNotFilled() async throws {
        for change in [
            "secret.type = 'text'", "secret.remove()", "secret.style.opacity = 0",
            "secret.disabled = true",
        ] {
            await open("<form><input id=secret type=password></form>")
            let message = try await click("secret")
            _ = try await run(change)
            let filled = try await fill(message)
            XCTAssertFalse(filled, change)
        }
        await open("<form><input id=secret type=password></form>")
        let message = try await click("secret")
        let elsewhere = try await fill(message, origin: "https://example.com")
        XCTAssertFalse(elsewhere)
        let values = try await values()
        XCTAssertEqual(values, ["secret": ""])
    }
}
