import AppKit

final class Shortcuts {
    struct Handlers {
        var switcher: (Int) -> Void
        var switching: () -> Bool
        var switcherClose: () -> Void
        var controlReleased: () -> Void
        var escape: () -> Bool
        var extensionCommand: (NSEvent) -> Bool
    }

    private let store: AppStore
    private let handlers: Handlers
    private var monitors: [Any] = []

    init(store: AppStore, handlers: Handlers) {
        self.store = store
        self.handlers = handlers
        monitors = [
            NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self else { return event }
                return handle(event) ? nil : event
            } as Any,
            NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
                if !event.modifierFlags.contains(.control) {
                    self?.handlers.controlReleased()
                }
                return event
            } as Any,
        ]
    }

    private func handle(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == 48, flags.contains(.control) {
            handlers.switcher(flags.contains(.shift) ? -1 : 1)
            return true
        }
        if handlers.switching(), let step = Self.arrowStep(event.keyCode) {
            handlers.switcher(step)
            return true
        }
        if handlers.switching(), event.charactersIgnoringModifiers?.lowercased() == "w" {
            handlers.switcherClose()
            return true
        }
        if event.keyCode == 53, flags.subtracting([.control, .shift]).isEmpty {
            return handlers.escape()
        }
        guard KeyCombo(event: event) != nil else { return false }
        return handlers.extensionCommand(event)
    }

    nonisolated static func arrowStep(_ keyCode: UInt16) -> Int? {
        switch keyCode {
        case 123, 126: -1
        case 124, 125: 1
        default: nil
        }
    }

    var views: [ShortcutView] {
        Command.allCases.map { command in
            let combo = Command.shortcut(for: command, overrides: store.state.shortcuts)
            return ShortcutView(
                action: command.rawValue,
                key: combo?.key,
                command: combo?.command ?? false,
                option: combo?.option ?? false,
                shift: combo?.shift ?? false,
                control: combo?.control ?? false
            )
        }
    }
}

extension KeyCombo {
    init?(event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.command) || flags.contains(.control) || flags.contains(.option)
        else { return nil }
        guard let key = Self.keyName(of: event) else { return nil }
        self.init(
            key,
            command: flags.contains(.command),
            option: flags.contains(.option),
            shift: flags.contains(.shift),
            control: flags.contains(.control)
        )
    }

    private static func keyName(of event: NSEvent) -> String? {
        switch event.keyCode {
        case 123: return "ArrowLeft"
        case 124: return "ArrowRight"
        case 125: return "ArrowDown"
        case 126: return "ArrowUp"
        case 36: return "Enter"
        case 53: return "Escape"
        case 48: return "Tab"
        default: break
        }
        let layout = event.charactersIgnoringModifiers ?? ""
        let latin = event.characters ?? ""
        let typed = layout.allSatisfy(\.isASCII) || !latin.allSatisfy(\.isASCII) ? layout : latin
        let characters = typed.lowercased()
        return characters.isEmpty ? nil : characters
    }
}
