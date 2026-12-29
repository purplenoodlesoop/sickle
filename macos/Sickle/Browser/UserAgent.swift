import AppKit

enum UserAgent {
    static let safari = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15"
        + " (KHTML, like Gecko) Version/\(safariVersion) Safari/605.1.15"

    static let safariVersion: String = {
        let installed = NSWorkspace.shared
            .urlForApplication(withBundleIdentifier: "com.apple.Safari")
            .flatMap(Bundle.init(url:))?
            .infoDictionary?["CFBundleShortVersionString"] as? String
        let digits = installed?.filter { $0.isNumber || $0 == "." } ?? ""
        return digits.isEmpty ? "26.0" : digits
    }()
}
