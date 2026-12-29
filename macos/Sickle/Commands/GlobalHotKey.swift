import Carbon.HIToolbox
import Foundation

final class GlobalHotKey {
    private nonisolated(unsafe) static var fire: () -> Void = {}
    private var reference: EventHotKeyRef?
    private var handler: EventHandlerRef?

    init(_ action: @escaping () -> Void) {
        Self.fire = action
        var type = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            Trace.begin("hotkey pressed")
            MainActor.assumeIsolated { GlobalHotKey.fire() }
            return noErr
        }, 1, &type, nil, &handler)
    }

    func register(_ combo: KeyCombo?) {
        if let reference { UnregisterEventHotKey(reference) }
        reference = nil
        guard let combo, let code = Self.keyCodes[combo.key] else { return }
        var modifiers: UInt32 = 0
        if combo.command { modifiers |= UInt32(cmdKey) }
        if combo.option { modifiers |= UInt32(optionKey) }
        if combo.shift { modifiers |= UInt32(shiftKey) }
        if combo.control { modifiers |= UInt32(controlKey) }
        let id = EventHotKeyID(signature: OSType(0x4B53_4854), id: 1)
        RegisterEventHotKey(UInt32(code), modifiers, id, GetApplicationEventTarget(), 0, &reference)
    }

    nonisolated static let keyCodes: [String: Int] = [
        "a": 0, "s": 1, "d": 2, "f": 3, "h": 4, "g": 5, "z": 6, "x": 7, "c": 8, "v": 9, "b": 11,
        "q": 12, "w": 13, "e": 14, "r": 15, "y": 16, "t": 17, "1": 18, "2": 19, "3": 20, "4": 21,
        "6": 22, "5": 23, "=": 24, "9": 25, "7": 26, "-": 27, "8": 28, "0": 29, "]": 30, "o": 31,
        "u": 32, "[": 33, "i": 34, "p": 35, "l": 37, "j": 38, "'": 39, "k": 40, ";": 41, "\\": 42,
        ",": 43, "/": 44, "n": 45, "m": 46, ".": 47, "`": 50, "Space": 49,
    ]
}
