import Foundation

/// Maps macOS virtual key codes (CGKeyCode / UInt16) to human-readable labels and symbols.
public enum KeyCodeMap {
    public static let modifierKeyCodes: [UInt16: KeyModifier] = [
        54: .command,   // Right Command
        55: .command,   // Left Command
        56: .shift,     // Left Shift
        57: .capsLock,  // Caps Lock
        58: .option,    // Left Option
        59: .control,   // Left Control
        60: .shift,     // Right Shift
        61: .option,    // Right Option
        62: .control,   // Right Control
        63: .function   // Fn / Globe
    ]

    public static let keyTable: [UInt16: KeyDescriptor] = [
        // Letters (ANSI layout key codes)
        0:  KeyDescriptor(keyCode: 0, label: "A"),
        1:  KeyDescriptor(keyCode: 1, label: "S"),
        2:  KeyDescriptor(keyCode: 2, label: "D"),
        3:  KeyDescriptor(keyCode: 3, label: "F"),
        4:  KeyDescriptor(keyCode: 4, label: "H"),
        5:  KeyDescriptor(keyCode: 5, label: "G"),
        6:  KeyDescriptor(keyCode: 6, label: "Z"),
        7:  KeyDescriptor(keyCode: 7, label: "X"),
        8:  KeyDescriptor(keyCode: 8, label: "C"),
        9:  KeyDescriptor(keyCode: 9, label: "V"),
        11: KeyDescriptor(keyCode: 11, label: "B"),
        12: KeyDescriptor(keyCode: 12, label: "Q"),
        13: KeyDescriptor(keyCode: 13, label: "W"),
        14: KeyDescriptor(keyCode: 14, label: "E"),
        15: KeyDescriptor(keyCode: 15, label: "R"),
        16: KeyDescriptor(keyCode: 16, label: "Y"),
        17: KeyDescriptor(keyCode: 17, label: "T"),
        31: KeyDescriptor(keyCode: 31, label: "O"),
        32: KeyDescriptor(keyCode: 32, label: "U"),
        34: KeyDescriptor(keyCode: 34, label: "I"),
        35: KeyDescriptor(keyCode: 35, label: "P"),
        37: KeyDescriptor(keyCode: 37, label: "L"),
        38: KeyDescriptor(keyCode: 38, label: "J"),
        40: KeyDescriptor(keyCode: 40, label: "K"),
        45: KeyDescriptor(keyCode: 45, label: "N"),
        46: KeyDescriptor(keyCode: 46, label: "M"),

        // Numbers & Symbols
        18: KeyDescriptor(keyCode: 18, label: "1"),
        19: KeyDescriptor(keyCode: 19, label: "2"),
        20: KeyDescriptor(keyCode: 20, label: "3"),
        21: KeyDescriptor(keyCode: 21, label: "4"),
        22: KeyDescriptor(keyCode: 22, label: "6"),
        23: KeyDescriptor(keyCode: 23, label: "5"),
        24: KeyDescriptor(keyCode: 24, label: "="),
        25: KeyDescriptor(keyCode: 25, label: "9"),
        26: KeyDescriptor(keyCode: 26, label: "7"),
        27: KeyDescriptor(keyCode: 27, label: "-"),
        28: KeyDescriptor(keyCode: 28, label: "8"),
        29: KeyDescriptor(keyCode: 29, label: "0"),
        30: KeyDescriptor(keyCode: 30, label: "]"),
        33: KeyDescriptor(keyCode: 33, label: "["),
        39: KeyDescriptor(keyCode: 39, label: "'"),
        41: KeyDescriptor(keyCode: 41, label: ";"),
        42: KeyDescriptor(keyCode: 42, label: "\\"),
        43: KeyDescriptor(keyCode: 43, label: ","),
        44: KeyDescriptor(keyCode: 44, label: "/"),
        47: KeyDescriptor(keyCode: 47, label: "."),
        50: KeyDescriptor(keyCode: 50, label: "`"),

        // Whitespace & Editing
        36: KeyDescriptor(keyCode: 36, label: "Return", symbol: "↩"),
        48: KeyDescriptor(keyCode: 48, label: "Tab", symbol: "⇥"),
        49: KeyDescriptor(keyCode: 49, label: "Space", symbol: "Space"),
        51: KeyDescriptor(keyCode: 51, label: "Delete", symbol: "⌫"),
        53: KeyDescriptor(keyCode: 53, label: "Esc", symbol: "⎋"),
        76: KeyDescriptor(keyCode: 76, label: "Enter", symbol: "⌤"),
        117: KeyDescriptor(keyCode: 117, label: "Fwd Del", symbol: "⌦"),

        // Navigation
        115: KeyDescriptor(keyCode: 115, label: "Home", symbol: "↖"),
        116: KeyDescriptor(keyCode: 116, label: "PgUp", symbol: "⇞"),
        119: KeyDescriptor(keyCode: 119, label: "End", symbol: "↘"),
        121: KeyDescriptor(keyCode: 121, label: "PgDn", symbol: "⇟"),
        123: KeyDescriptor(keyCode: 123, label: "Left", symbol: "←"),
        124: KeyDescriptor(keyCode: 124, label: "Right", symbol: "→"),
        125: KeyDescriptor(keyCode: 125, label: "Down", symbol: "↓"),
        126: KeyDescriptor(keyCode: 126, label: "Up", symbol: "↑"),

        // Modifiers
        54: KeyDescriptor(keyCode: 54, label: "R Cmd", symbol: "⌘", isModifier: true),
        55: KeyDescriptor(keyCode: 55, label: "L Cmd", symbol: "⌘", isModifier: true),
        56: KeyDescriptor(keyCode: 56, label: "L Shift", symbol: "⇧", isModifier: true),
        57: KeyDescriptor(keyCode: 57, label: "Caps", symbol: "⇪", isModifier: true),
        58: KeyDescriptor(keyCode: 58, label: "L Opt", symbol: "⌥", isModifier: true),
        59: KeyDescriptor(keyCode: 59, label: "L Ctrl", symbol: "⌃", isModifier: true),
        60: KeyDescriptor(keyCode: 60, label: "R Shift", symbol: "⇧", isModifier: true),
        61: KeyDescriptor(keyCode: 61, label: "R Opt", symbol: "⌥", isModifier: true),
        62: KeyDescriptor(keyCode: 62, label: "R Ctrl", symbol: "⌃", isModifier: true),
        63: KeyDescriptor(keyCode: 63, label: "Fn", symbol: "fn", isModifier: true),

        // Function Keys
        122: KeyDescriptor(keyCode: 122, label: "F1"),
        120: KeyDescriptor(keyCode: 120, label: "F2"),
        99:  KeyDescriptor(keyCode: 99, label: "F3"),
        118: KeyDescriptor(keyCode: 118, label: "F4"),
        96:  KeyDescriptor(keyCode: 96, label: "F5"),
        97:  KeyDescriptor(keyCode: 97, label: "F6"),
        98:  KeyDescriptor(keyCode: 98, label: "F7"),
        100: KeyDescriptor(keyCode: 100, label: "F8"),
        101: KeyDescriptor(keyCode: 101, label: "F9"),
        109: KeyDescriptor(keyCode: 109, label: "F10"),
        103: KeyDescriptor(keyCode: 103, label: "F11"),
        111: KeyDescriptor(keyCode: 111, label: "F12"),
        105: KeyDescriptor(keyCode: 105, label: "F13"),
        107: KeyDescriptor(keyCode: 107, label: "F14"),
        113: KeyDescriptor(keyCode: 113, label: "F15"),
        106: KeyDescriptor(keyCode: 106, label: "F16"),

        // Numpad
        65: KeyDescriptor(keyCode: 65, label: "Num ."),
        67: KeyDescriptor(keyCode: 67, label: "Num *"),
        69: KeyDescriptor(keyCode: 69, label: "Num +"),
        71: KeyDescriptor(keyCode: 71, label: "Clear"),
        75: KeyDescriptor(keyCode: 75, label: "Num /"),
        78: KeyDescriptor(keyCode: 78, label: "Num -"),
        81: KeyDescriptor(keyCode: 81, label: "Num ="),
        82: KeyDescriptor(keyCode: 82, label: "Num 0"),
        83: KeyDescriptor(keyCode: 83, label: "Num 1"),
        84: KeyDescriptor(keyCode: 84, label: "Num 2"),
        85: KeyDescriptor(keyCode: 85, label: "Num 3"),
        86: KeyDescriptor(keyCode: 86, label: "Num 4"),
        87: KeyDescriptor(keyCode: 87, label: "Num 5"),
        88: KeyDescriptor(keyCode: 88, label: "Num 6"),
        89: KeyDescriptor(keyCode: 89, label: "Num 7"),
        91: KeyDescriptor(keyCode: 91, label: "Num 8"),
        92: KeyDescriptor(keyCode: 92, label: "Num 9")
    ]

    public static func descriptor(for keyCode: UInt16, fallbackCharacters: String? = nil) -> KeyDescriptor {
        if let known = keyTable[keyCode] {
            return known
        }
        if let chars = fallbackCharacters?.trimmingCharacters(in: .whitespacesAndNewlines), !chars.isEmpty {
            return KeyDescriptor(keyCode: keyCode, label: chars.uppercased())
        }
        return KeyDescriptor(keyCode: keyCode, label: "Key \(keyCode)")
    }

    /// Formats a modifier list + primary key label into a canonical combo string, e.g. "⌘+⇧+P".
    public static func formatCombo(modifiers: [KeyModifier], keyLabel: String) -> String {
        let orderedMods = KeyModifier.displayOrder
            .filter { modifiers.contains($0) }
            .map(\.symbol)
        if orderedMods.isEmpty {
            return keyLabel
        }
        return (orderedMods + [keyLabel]).joined(separator: "+")
    }

    /// Normalizes a user-entered combo string (e.g. "cmd + shift + p" or "⌘+⇧+P") into canonical form.
    public static func normalizeCombo(_ raw: String) -> String {
        let tokens = raw
            .split(whereSeparator: { $0 == "+" || $0 == " " })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var mods: Set<KeyModifier> = []
        var keys: [String] = []

        for token in tokens {
            let lower = token.lowercased()
            switch lower {
            case "cmd", "command", "⌘":
                mods.insert(.command)
            case "shift", "⇧":
                mods.insert(.shift)
            case "opt", "option", "alt", "⌥":
                mods.insert(.option)
            case "ctrl", "control", "⌃":
                mods.insert(.control)
            case "fn", "function", "globe":
                mods.insert(.function)
            case "caps", "capslock", "⇪":
                mods.insert(.capsLock)
            default:
                keys.append(normalizeKeyToken(token))
            }
        }

        let orderedMods = KeyModifier.displayOrder.filter { mods.contains($0) }.map(\.symbol)
        return (orderedMods + keys).joined(separator: "+")
    }

    private static func normalizeKeyToken(_ token: String) -> String {
        switch token.lowercased() {
        case "space", "spacebar": return "Space"
        case "return", "enter", "↩": return "↩"
        case "tab", "⇥": return "⇥"
        case "esc", "escape", "⎋": return "⎋"
        case "del", "delete", "backspace", "⌫": return "⌫"
        case "up", "↑": return "↑"
        case "down", "↓": return "↓"
        case "left", "←": return "←"
        case "right", "→": return "→"
        default:
            return token.count == 1 ? token.uppercased() : token
        }
    }
}
