import AppKit

enum Clipboard {
    static func copy(_ tabs: [Tab], format: String) {
        let text: String = switch format {
        case "markdown": tabs.map { "- [\($0.displayTitle)](\($0.url.absoluteString))" }
            .joined(separator: "\n")
        case "html":
            tabs.map {
                "<li><a href=\"\(ErrorPage.escaped($0.url.absoluteString))\">"
                    + "\(ErrorPage.escaped($0.displayTitle))</a></li>"
            }
            .joined(separator: "\n")
        case "titleAndUrl": tabs.map { "\($0.displayTitle)\n\($0.url.absoluteString)" }
            .joined(separator: "\n\n")
        default: tabs.map(\.url.absoluteString).joined(separator: "\n")
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
