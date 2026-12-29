import AppKit
import WebKit

extension ExtensionStore {
    nonisolated static let commandPrefix = "extension:"

    private static let specialKeys: [String: String] = [
        "ArrowUp": "\u{F700}", "ArrowDown": "\u{F701}", "ArrowLeft": "\u{F702}",
        "ArrowRight": "\u{F703}",
    ]

    func perform(_ event: NSEvent) -> Bool {
        contexts.values.contains { $0.performCommand(for: event) }
    }

    var shortcutViews: [ShortcutView] {
        ledger.extensions.compactMap { record -> [ShortcutView]? in
            guard let context = contexts[record.id] else { return nil }
            let name = context.webExtension.displayName ?? record.name
            return context.commands.map { command in
                let combo = Self.combo(of: command)
                return ShortcutView(
                    action: Self.action(record.id, command.id),
                    title: "\(name): \(command.title)",
                    key: combo?.key,
                    command: combo?.command ?? false,
                    option: combo?.option ?? false,
                    shift: combo?.shift ?? false,
                    control: combo?.control ?? false
                )
            }
        }.flatMap(\.self)
    }

    func bind(_ action: String, to combo: KeyCombo?) {
        guard let (id, commandID) = Self.parts(of: action), let context = contexts[id],
              let command = context.commands.first(where: { $0.id == commandID })
        else { return }
        Self.apply(combo ?? suggestedKeys[action] ?? nil, to: command)
    }

    func applyBindings(to context: WKWebExtensionContext, id: String) {
        let stored = bindings()
        for command in context.commands {
            let action = Self.action(id, command.id)
            if suggestedKeys[action] == nil {
                suggestedKeys[action] = .some(Self.combo(of: command))
            }
            if let combo = stored[action] {
                Self.apply(combo, to: command)
            }
        }
    }

    nonisolated static func action(_ id: String, _ command: String) -> String {
        "\(commandPrefix)\(id):\(command)"
    }

    nonisolated static func parts(of action: String) -> (String, String)? {
        guard action.hasPrefix(commandPrefix) else { return nil }
        let rest = action.dropFirst(commandPrefix.count)
        guard let separator = rest.firstIndex(of: ":") else { return nil }
        return (String(rest[..<separator]), String(rest[rest.index(after: separator)...]))
    }

    static func combo(of command: WKWebExtension.Command) -> KeyCombo? {
        guard let key = command.activationKey, !key.isEmpty else { return nil }
        let flags = command.modifierFlags
        return KeyCombo(
            specialKeys.first { $0.value == key }?.key ?? key.lowercased(),
            command: flags.contains(.command),
            option: flags.contains(.option),
            shift: flags.contains(.shift),
            control: flags.contains(.control)
        )
    }

    static func apply(_ combo: KeyCombo?, to command: WKWebExtension.Command) {
        guard let combo,
              let key = specialKeys[combo.key] ?? (combo.key.count == 1 ? combo.key : nil)
        else {
            command.activationKey = nil
            return
        }
        var flags: NSEvent.ModifierFlags = []
        if combo.command { flags.insert(.command) }
        if combo.option { flags.insert(.option) }
        if combo.shift { flags.insert(.shift) }
        if combo.control { flags.insert(.control) }
        command.activationKey = key
        command.modifierFlags = flags
    }
}
