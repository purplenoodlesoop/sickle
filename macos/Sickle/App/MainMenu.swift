import AppKit

@MainActor
enum MainMenu {
    static func build(overrides: [String: KeyCombo]) -> NSMenu {
        let menu = NSMenu()
        menu.addItem(applicationMenu(overrides))
        menu.addItem(fileMenu(overrides))
        menu.addItem(editMenu(overrides))
        menu.addItem(viewMenu(overrides))
        menu.addItem(tabMenu(overrides))
        menu.addItem(spaceMenu(overrides))
        menu.addItem(windowMenu())
        return menu
    }

    private static func submenu(
        _ title: String, _ entries: [NSMenuItem?], overrides _: [String: KeyCombo]
    ) -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: title)
        for entry in entries {
            menu.addItem(entry ?? .separator())
        }
        item.submenu = menu
        return item
    }

    private static func command(_ command: Command, _ overrides: [String: KeyCombo]) -> NSMenuItem {
        CommandMenu.item(command, overrides: overrides)
    }

    private static func applicationMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        let services = NSMenuItem(title: "Services", action: nil, keyEquivalent: "")
        services.submenu = NSMenu(title: "Services")
        NSApp.servicesMenu = services.submenu
        let others = NSMenuItem(
            title: "Hide Others", action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        others.keyEquivalentModifierMask = [.command, .option]
        let update = NSMenuItem(
            title: "Restart to Update", action: #selector(AppDelegate.restartToUpdate(_:)),
            keyEquivalent: ""
        )
        update.tag = SelfUpdate.menuTag
        update.isHidden = true
        return submenu("Sickle", [
            update, command(.settings, overrides), nil,
            command(.makeDefaultBrowser, overrides),
            passwordApps(), nil,
            command(.clearSiteData, overrides), command(.clearAllData, overrides), nil,
            services, nil,
            NSMenuItem(
                title: "Hide Sickle",
                action: #selector(NSApplication.hide(_:)),
                keyEquivalent: "h"
            ),
            others,
            NSMenuItem(
                title: "Show All", action: #selector(NSApplication.unhideAllApplications(_:)),
                keyEquivalent: ""
            ),
            nil,
            NSMenuItem(
                title: "Quit Sickle",
                action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"
            ),
        ], overrides: overrides)
    }

    private static func passwordApps() -> NSMenuItem {
        NSMenuItem(
            title: "Password Apps…", action: #selector(AppDelegate.showPasswordApps(_:)),
            keyEquivalent: ""
        )
    }

    private static func fileMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        let incognito = NSMenuItem(
            title: "New Incognito Window",
            action: #selector(AppDelegate.newPrivateWindow(_:)),
            keyEquivalent: "N"
        )
        incognito.keyEquivalentModifierMask = [.command, .shift]
        return submenu("File", [
            command(.newTab, overrides), command(.newFolder, overrides),
            command(.newSpace, overrides), incognito, command(.openLittle, overrides), nil,
            command(.openFile, overrides), nil,
            command(.duplicateTab, overrides), command(.closeTab, overrides),
            command(.reopenClosed, overrides), command(.archiveTab, overrides), nil,
            command(.printPage, overrides),
        ], overrides: overrides)
    }

    private static func editMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        let plain = NSMenuItem(
            title: "Paste and Match Style",
            action: #selector(NSTextView.pasteAsPlainText(_:)),
            keyEquivalent: "V"
        )
        plain.keyEquivalentModifierMask = [.command, .option, .shift]
        return submenu("Edit", [
            NSMenuItem(title: "Undo", action: Selector(("undo:")), keyEquivalent: "z"),
            NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "Z"), nil,
            NSMenuItem(title: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x"),
            NSMenuItem(title: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c"),
            NSMenuItem(title: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v"),
            plain,
            NSMenuItem(
                title: "Select All",
                action: #selector(NSText.selectAll(_:)),
                keyEquivalent: "a"
            ),
            nil, command(.findInPage, overrides), command(.findNext, overrides),
            command(.findPrevious, overrides), command(.findSelection, overrides), nil,
            spellingMenu(),
        ], overrides: overrides)
    }

    private static func viewMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        submenu("View", [
            command(.toggleSidebar, overrides), command(.reload, overrides),
            command(.hardReload, overrides),
            command(.back, overrides), command(.forward, overrides), nil,
            command(.zoomIn, overrides), command(.zoomOut, overrides),
            command(.zoomReset, overrides), nil,
            command(.translate, overrides), command(.showOriginal, overrides), nil,
            command(.boosts, overrides), command(.toggleArchive, overrides),
        ], overrides: overrides)
    }

    private static func tabMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        let favorites: [Command] = [
            .favorite1, .favorite2, .favorite3, .favorite4, .favorite5, .favorite6, .favorite7,
            .favorite8, .favorite9,
        ]
        return submenu("Tab", [
            command(.commandBar, overrides), command(.nextTab, overrides),
            command(.previousTab, overrides), nil,
            command(.pinTab, overrides), command(.favoriteTab, overrides),
            command(.renameTab, overrides), command(.copyLink, overrides),
            command(.copyLinkMarkdown, overrides), command(.resetHome, overrides), nil,
        ] + favorites.map { command($0, overrides) }, overrides: overrides)
    }

    private static func spaceMenu(_ overrides: [String: KeyCombo]) -> NSMenuItem {
        let spaces: [Command] = [
            .space1, .space2, .space3, .space4, .space5, .space6, .space7, .space8, .space9,
        ]
        return submenu("Space", [
            command(.nextSpace, overrides), command(.previousSpace, overrides), nil,
        ] + spaces.map { command($0, overrides) }, overrides: overrides)
    }

    private static func spellingMenu() -> NSMenuItem {
        let item = NSMenuItem(title: "Spelling and Grammar", action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: "Spelling and Grammar")
        submenu.addItem(
            withTitle: "Show Spelling and Grammar",
            action: #selector(NSText.showGuessPanel(_:)),
            keyEquivalent: ":"
        )
        submenu.addItem(
            withTitle: "Check Document Now",
            action: #selector(NSText.checkSpelling(_:)),
            keyEquivalent: ";"
        )
        submenu.addItem(.separator())
        submenu.addItem(
            withTitle: "Check Spelling While Typing",
            action: #selector(NSTextView.toggleContinuousSpellChecking(_:)),
            keyEquivalent: ""
        )
        submenu.addItem(
            withTitle: "Check Grammar With Spelling",
            action: #selector(NSTextView.toggleGrammarChecking(_:)),
            keyEquivalent: ""
        )
        submenu.addItem(
            withTitle: "Correct Spelling Automatically",
            action: #selector(NSTextView.toggleAutomaticSpellingCorrection(_:)),
            keyEquivalent: ""
        )
        item.submenu = submenu
        return item
    }

    private static func windowMenu() -> NSMenuItem {
        let item = NSMenuItem()
        let submenu = NSMenu(title: "Window")
        submenu.addItem(
            withTitle: "Minimize",
            action: #selector(NSWindow.performMiniaturize(_:)),
            keyEquivalent: "m"
        )
        submenu.addItem(
            withTitle: "Close",
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: ""
        )
        item.submenu = submenu
        NSApp.windowsMenu = submenu
        return item
    }
}
