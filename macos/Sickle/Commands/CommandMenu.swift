import AppKit

@MainActor
enum CommandMenu {
    static func item(_ command: Command, overrides: [String: KeyCombo]) -> NSMenuItem {
        let item = NSMenuItem(
            title: title(of: command),
            action: #selector(AppDelegate.runCommand(_:)),
            keyEquivalent: ""
        )
        item.representedObject = command.rawValue
        apply(Command.shortcut(for: command, overrides: overrides), to: item)
        return item
    }

    static func refresh(_ menu: NSMenu, overrides: [String: KeyCombo]) {
        for item in menu.items {
            if let raw = item.representedObject as? String, let command = Command(rawValue: raw) {
                apply(Command.shortcut(for: command, overrides: overrides), to: item)
            }
            if let submenu = item.submenu { refresh(submenu, overrides: overrides) }
        }
    }

    private static func apply(_ combo: KeyCombo?, to item: NSMenuItem) {
        guard let combo, let key = equivalent(of: combo.key) else {
            item.keyEquivalent = ""
            return
        }
        item.keyEquivalent = key
        var mask: NSEvent.ModifierFlags = []
        if combo.command { mask.insert(.command) }
        if combo.option { mask.insert(.option) }
        if combo.shift { mask.insert(.shift) }
        if combo.control { mask.insert(.control) }
        item.keyEquivalentModifierMask = mask
    }

    nonisolated static func equivalent(of key: String) -> String? {
        let function: Int? = switch key {
        case "ArrowLeft": NSLeftArrowFunctionKey
        case "ArrowRight": NSRightArrowFunctionKey
        case "ArrowUp": NSUpArrowFunctionKey
        case "ArrowDown": NSDownArrowFunctionKey
        default: nil
        }
        if let function, let scalar = UnicodeScalar(function) { return String(Character(scalar)) }
        return switch key {
        case "Enter": "\r"
        case "Tab": "\t"
        case "Escape": "\u{1B}"
        case "Space": " "
        default: key.count == 1 ? key.lowercased() : nil
        }
    }

    static func title(of command: Command) -> String {
        if let number = command.spaceNumber { return "Space \(number)" }
        if let number = command.favoriteNumber { return "Favorite \(number)" }
        return titles[command] ?? command.rawValue
    }

    private static let titles: [Command: String] = [
        .commandBar: "Command Bar", .newTab: "New Tab", .closeTab: "Close Tab",
        .reopenClosed: "Reopen Closed Tab", .nextTab: "Next Tab", .previousTab: "Previous Tab",
        .reload: "Reload Page", .hardReload: "Reload Page Without Cache",
        .back: "Back", .forward: "Forward",
        .toggleSidebar: "Toggle Sidebar", .pinTab: "Pin Tab", .favoriteTab: "Add to Favorites",
        .renameTab: "Rename Tab", .copyLink: "Copy Link",
        .copyLinkMarkdown: "Copy Link as Markdown", .resetHome: "Return Home",
        .nextSpace: "Next Space", .previousSpace: "Previous Space", .newSpace: "New Space",
        .toggleArchive: "Archive", .settings: "Settings…", .boosts: "Boosts",
        .translate: "Translate Page", .showOriginal: "Show Original", .newFolder: "New Folder",
        .archiveTab: "Archive Tab", .zoomIn: "Zoom In", .zoomOut: "Zoom Out",
        .zoomReset: "Actual Size", .findInPage: "Find…",
        .findNext: "Find Next", .findPrevious: "Find Previous",
        .findSelection: "Use Selection for Find", .printPage: "Print…",
        .duplicateTab: "Duplicate Tab", .openLittle: "Command Bar Anywhere",
        .clearSiteData: "Clear Data for This Site…", .clearAllData: "Clear All Website Data…",
        .openFile: "Open File…", .makeDefaultBrowser: "Make Sickle the Default Browser",
    ]
}
