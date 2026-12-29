import Foundation

enum Command: String, CaseIterable {
    case commandBar
    case newTab
    case closeTab
    case reopenClosed
    case nextTab
    case previousTab
    case reload
    case hardReload
    case back
    case forward
    case toggleSidebar
    case pinTab
    case favoriteTab
    case renameTab
    case copyLink
    case copyLinkMarkdown
    case resetHome
    case nextSpace
    case previousSpace
    case space1, space2, space3, space4, space5, space6, space7, space8, space9
    case newSpace
    case toggleArchive
    case settings
    case boosts
    case translate
    case showOriginal
    case newFolder
    case archiveTab
    case zoomIn
    case zoomOut
    case zoomReset
    case findInPage
    case findNext
    case findPrevious
    case findSelection
    case printPage
    case duplicateTab
    case openLittle
    case clearSiteData
    case clearAllData
    case openFile
    case makeDefaultBrowser
    case favorite1, favorite2, favorite3, favorite4, favorite5, favorite6, favorite7, favorite8,
         favorite9

    var spaceNumber: Int? {
        guard rawValue.hasPrefix("space"),
              let number = Int(rawValue.dropFirst(5)) else { return nil }
        return number
    }

    var favoriteNumber: Int? {
        guard rawValue.hasPrefix("favorite"),
              let number = Int(rawValue.dropFirst(8)) else { return nil }
        return number
    }

    var defaultShortcut: KeyCombo? {
        switch self {
        case .commandBar: KeyCombo("l", command: true)
        case .newTab: KeyCombo("t", command: true)
        case .closeTab: KeyCombo("w", command: true)
        case .reopenClosed: KeyCombo("t", command: true, shift: true)
        case .nextTab: KeyCombo("ArrowDown", command: true, option: true)
        case .previousTab: KeyCombo("ArrowUp", command: true, option: true)
        case .reload: KeyCombo("r", command: true)
        case .hardReload: KeyCombo("r", command: true, shift: true)
        case .back: KeyCombo("[", command: true)
        case .forward: KeyCombo("]", command: true)
        case .toggleSidebar: KeyCombo("s", command: true)
        case .pinTab: KeyCombo("d", command: true)
        case .favoriteTab: KeyCombo("d", command: true, shift: true)
        case .renameTab: KeyCombo("r", command: true, control: true)
        case .copyLink: KeyCombo("c", command: true, shift: true)
        case .copyLinkMarkdown: KeyCombo("c", command: true, option: true, shift: true)
        case .resetHome: KeyCombo("h", command: true, shift: true)
        case .nextSpace: KeyCombo("ArrowRight", command: true, option: true)
        case .previousSpace: KeyCombo("ArrowLeft", command: true, option: true)
        case .space1, .space2, .space3, .space4, .space5, .space6, .space7, .space8, .space9:
            KeyCombo("\(spaceNumber ?? 0)", control: true)
        case .newSpace: KeyCombo("n", command: true, control: true)
        case .toggleArchive: KeyCombo("a", command: true, shift: true)
        case .settings: KeyCombo(",", command: true)
        case .boosts: KeyCombo("b", command: true, shift: true)
        case .translate: KeyCombo("t", command: true, option: true)
        case .showOriginal: KeyCombo("t", command: true, option: true, shift: true)
        case .newFolder: KeyCombo("n", command: true, option: true, shift: true)
        case .archiveTab: KeyCombo("w", command: true, shift: true)
        case .zoomIn: KeyCombo("=", command: true)
        case .zoomOut: KeyCombo("-", command: true)
        case .zoomReset: KeyCombo("0", command: true)
        case .findInPage: KeyCombo("f", command: true)
        case .findNext: KeyCombo("g", command: true)
        case .findPrevious: KeyCombo("g", command: true, shift: true)
        case .findSelection: KeyCombo("e", command: true)
        case .printPage: KeyCombo("p", command: true)
        case .duplicateTab, .clearSiteData, .clearAllData, .makeDefaultBrowser: nil
        case .openFile: KeyCombo("o", command: true)
        case .openLittle: KeyCombo("n", command: true, option: true)
        case .favorite1, .favorite2, .favorite3, .favorite4, .favorite5, .favorite6, .favorite7,
             .favorite8, .favorite9:
            KeyCombo("\(favoriteNumber ?? 0)", command: true)
        }
    }

    static func shortcut(for command: Command, overrides: [String: KeyCombo]) -> KeyCombo? {
        overrides[command.rawValue] ?? command.defaultShortcut
    }
}
