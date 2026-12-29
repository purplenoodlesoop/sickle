import AppKit

enum Haptics {
    static func drop() { play(.generic) }
    static func pin() { play(.levelChange) }
    static func snap() { play(.alignment) }

    static func named(_ kind: String) {
        switch kind {
        case "swipe", "snap": snap()
        case "pin": pin()
        default: drop()
        }
    }

    private static func play(_ pattern: NSHapticFeedbackManager.FeedbackPattern) {
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
    }
}
