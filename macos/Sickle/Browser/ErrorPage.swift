import Foundation

nonisolated enum ErrorPage {
    static func ignores(_ error: NSError) -> Bool {
        if error.domain == NSURLErrorDomain, error.code == NSURLErrorCancelled { return true }
        return error.domain == "WebKitErrorDomain" && [102, 204].contains(error.code)
    }

    static func html(for error: NSError, url: URL, bypass: URL? = nil) -> String {
        let host = escaped(url.host() ?? url.absoluteString)
        let reason = escaped(error.localizedDescription)
        let target = (try? JSONSerialization.data(withJSONObject: [url.absoluteString]))
            .flatMap { String(bytes: $0, encoding: .utf8) } ?? "[\"about:blank\"]"
        let visit = bypass.map {
            "<button class=\"visit\" onclick=\"location.href='\($0.absoluteString)'\">"
                + "Visit Anyway</button>"
        } ?? ""
        return """
        <!doctype html><html><head><meta charset="utf-8">
        <meta name="color-scheme" content="light dark"><title>Sickle can’t open this page</title>
        <style>
        body{font:15px/1.5 -apple-system,system-ui;margin:0;display:flex;min-height:100vh;
        align-items:center;justify-content:center;color:#333;background:#f6f6f6}
        @media(prefers-color-scheme:dark){body{color:#ddd;background:#1d1d1f}}
        main{max-width:420px;padding:32px}h1{font-size:20px;margin:0 0 8px}
        p{margin:0 0 6px;opacity:.75}code{word-break:break-all}
        button{margin-top:18px;font:inherit;padding:6px 16px;border-radius:8px;border:1px solid
        currentColor;background:transparent;color:inherit;cursor:pointer}
        button.visit{opacity:.7;margin-left:8px}
        </style></head><body><main>
        <h1>Sickle can’t open this page</h1>
        <p><code>\(host)</code></p><p>\(reason)</p>
        <button onclick="location.replace(\(target)[0])">Try again</button> \(visit)
        </main></body></html>
        """
    }

    static func escaped(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}
