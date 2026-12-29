import Foundation

final class Translator {
    private var queue: [PendingBatch] = []
    private var working = false
    var pageTranslated: (TabID) -> Void = { _ in }
    var failed: (TabID, String) -> Void = { _, _ in }
    var apply: (TabID, Int, [String]) -> Void = { _, _, _ in }
    var target: () -> String = { GoogleTranslate.target(for: Locale.current) }

    func received(tab: TabID, start: Int, texts: [String], total: Int) {
        if texts.isEmpty, total == 0 {
            pageTranslated(tab)
            return
        }
        queue.append(PendingBatch(tab: tab, start: start, texts: texts))
        drain()
    }

    private func drain() {
        guard !working, let batch = queue.first else { return }
        working = true
        queue.removeFirst()
        let target = target()
        Task { [weak self] in
            guard let self else { return }
            do {
                let translated = try await GoogleTranslate.translate(batch.texts, to: target)
                applied(batch.tab, start: batch.start, texts: translated)
            } catch {
                failed(batch.tab, error.localizedDescription)
                queue.removeAll { $0.tab == batch.tab }
            }
            working = false
            drain()
        }
    }

    private func applied(_ tab: TabID, start: Int, texts: [String]) {
        apply(tab, start, texts)
        if !queue.contains(where: { $0.tab == tab }) {
            pageTranslated(tab)
        }
    }
}

struct PendingBatch {
    var tab: TabID
    var start: Int
    var texts: [String]
}

nonisolated enum GoogleTranslate {
    static let endpoint = "https://translate.googleapis.com/translate_a/t"

    enum Failure: LocalizedError {
        case status(Int)
        case shape

        var errorDescription: String? {
            switch self {
            case let .status(code): "Google Translate answered \(code)"
            case .shape: "Google Translate answered in an unexpected form"
            }
        }
    }

    static func target(for locale: Locale) -> String {
        let language = locale.language
        let code = language.languageCode?.identifier ?? "en"
        guard code == "zh" else { return code }
        return language.script?.identifier == "Hant" ? "zh-TW" : "zh-CN"
    }

    static func request(_ texts: [String], to target: String) -> URLRequest {
        var components = URLComponents(string: endpoint) ?? URLComponents()
        components.queryItems = [
            URLQueryItem(name: "client", value: "gtx"),
            URLQueryItem(name: "sl", value: "auto"),
            URLQueryItem(name: "tl", value: target),
            URLQueryItem(name: "format", value: "text"),
        ]
        var request = URLRequest(url: components.url ?? URL(fileURLWithPath: "/"))
        request.httpMethod = "POST"
        request.setValue(
            "application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type"
        )
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&+=")
        request.httpBody = texts
            .map { "q=" + ($0.addingPercentEncoding(withAllowedCharacters: allowed) ?? "") }
            .joined(separator: "&")
            .data(using: .utf8)
        return request
    }

    static func translate(_ texts: [String], to target: String) async throws -> [String] {
        let (data, response) = try await URLSession.shared.data(for: request(texts, to: target))
        if let http = response as? HTTPURLResponse, !(200 ..< 300).contains(http.statusCode) {
            throw Failure.status(http.statusCode)
        }
        let parsed = try parse(data)
        guard parsed.count == texts.count else { throw Failure.shape }
        return parsed
    }

    static func parse(_ data: Data) throws -> [String] {
        guard let items = try JSONSerialization.jsonObject(with: data) as? [Any] else {
            throw Failure.shape
        }
        return try items.map { item in
            if let text = item as? String { return text }
            if let pair = item as? [Any], let text = pair.first as? String { return text }
            throw Failure.shape
        }
    }
}
