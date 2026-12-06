import Foundation

public enum KeyModifier: String, CaseIterable, Codable, Sendable, Hashable {
    case control
    case option
    case shift
    case command
    case function
    case capsLock

    /// Canonical display order used across macOS menus and keybind notations.
    public static let displayOrder: [KeyModifier] = [
        .control, .option, .shift, .command, .function, .capsLock
    ]

    public var symbol: String {
        switch self {
        case .control: return "⌃"
        case .option: return "⌥"
        case .shift: return "⇧"
        case .command: return "⌘"
        case .function: return "fn"
        case .capsLock: return "⇪"
        }
    }

    public var name: String {
        switch self {
        case .control: return "Ctrl"
        case .option: return "Opt"
        case .shift: return "Shift"
        case .command: return "Cmd"
        case .function: return "Fn"
        case .capsLock: return "Caps"
        }
    }
}

public struct KeyDescriptor: Sendable, Hashable {
    public let keyCode: UInt16
    public let label: String
    public let symbol: String?
    public let isModifier: Bool

    public init(keyCode: UInt16, label: String, symbol: String? = nil, isModifier: Bool = false) {
        self.keyCode = keyCode
        self.label = label
        self.symbol = symbol
        self.isModifier = isModifier
    }

    public var displayText: String {
        symbol ?? label
    }
}

public struct ActiveKey: Identifiable, Sendable, Equatable {
    public var id: UInt16 { keyCode }
    public let keyCode: UInt16
    public let label: String
    public let symbol: String?
    public let isModifier: Bool
    public let pressedAt: Date
    public var repeatCount: Int

    public init(
        keyCode: UInt16,
        label: String,
        symbol: String? = nil,
        isModifier: Bool = false,
        pressedAt: Date = Date(),
        repeatCount: Int = 0
    ) {
        self.keyCode = keyCode
        self.label = label
        self.symbol = symbol
        self.isModifier = isModifier
        self.pressedAt = pressedAt
        self.repeatCount = repeatCount
    }

    public var displayText: String {
        symbol ?? label
    }
}

public struct KeyHistoryItem: Identifiable, Sendable, Equatable {
    public let id: UUID
    public let timestamp: Date
    public let keyCode: UInt16
    public let modifiers: [KeyModifier]
    public let keyLabel: String
    public let comboDisplay: String
    public let bindLabel: String?
    public var holdDuration: TimeInterval?

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        keyCode: UInt16,
        modifiers: [KeyModifier],
        keyLabel: String,
        comboDisplay: String,
        bindLabel: String? = nil,
        holdDuration: TimeInterval? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.keyLabel = keyLabel
        self.comboDisplay = comboDisplay
        self.bindLabel = bindLabel
        self.holdDuration = holdDuration
    }
}

public struct BindMapping: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public var combo: String
    public var label: String
    public var note: String

    public init(id: UUID = UUID(), combo: String, label: String, note: String = "") {
        self.id = id
        self.combo = combo
        self.label = label
        self.note = note
    }
}

public enum CaptureFilter: String, CaseIterable, Codable, Sendable, Identifiable {
    case allKeys = "All Keys"
    case shortcutsOnly = "Shortcuts Only"

    public var id: String { rawValue }
}

public enum KeyCaptureSource: String, Sendable {
    case globalEventTap = "Global (All Apps)"
    case localWindowOnly = "In-App Only"
    case paused = "Paused"
}
