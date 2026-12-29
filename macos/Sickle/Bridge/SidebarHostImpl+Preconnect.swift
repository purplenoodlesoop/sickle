import Foundation

extension SidebarHostImpl {
    func preconnect(resultId: String, query: String) {
        let parts = resultId.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return }
        let target: URL? = switch parts[0] {
        case "url": URL(string: parts[1])
        case "search": URLGuess.search(query)
        case "archived": store.state.archive.first { $0.tab.id.rawValue == parts[1] }?.tab.url
        default: nil
        }
        guard let target else { return }
        let via = window.selectedTab.flatMap { context.registry.host($0.id) }
            ?? context.registry.live.first
        Preconnector.shared.warm(target, via: via?.webView)
    }
}
