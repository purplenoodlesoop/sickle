import Foundation

nonisolated enum URLGuess {
    static func url(from text: String) -> URL? {
        if text.contains(" ") { return nil }
        if let url = URL(string: text), let scheme = url.scheme,
           ["http", "https", "file"].contains(scheme)
        {
            return url
        }
        if text == "localhost" || text.hasPrefix("localhost:") || text.hasPrefix("127.0.0.1") {
            return URL(string: "http://\(text)")
        }
        let host = text.split(separator: "/").first.map(String.init) ?? text
        guard host.contains("."), !host.hasPrefix("."), !host.hasSuffix(".") else { return nil }
        return URL(string: "https://\(text)")
    }

    static func search(_ query: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.google.com"
        components.path = "/search"
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        return components.url ?? URL(fileURLWithPath: "/")
    }

    static let blank = URL(string: "about:blank") ?? URL(fileURLWithPath: "/")

    static var home: URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.google.com"
        components.path = "/"
        return components.url ?? URL(fileURLWithPath: "/")
    }
}
