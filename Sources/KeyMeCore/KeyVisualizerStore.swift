import Foundation
import Observation

@MainActor
@Observable
public final class KeyVisualizerStore {
    public private(set) var activeKeys: [ActiveKey] = []
    public private(set) var activeModifiers: Set<KeyModifier> = []
    public private(set) var history: [KeyHistoryItem] = []
    public private(set) var bindings: [BindMapping] = []

    public var isPaused: Bool = false {
        didSet {
            if isPaused {
                activeKeys.removeAll()
                activeModifiers.removeAll()
            }
        }
    }

    public var captureFilter: CaptureFilter = .allKeys
    public var hasAccessibilityPermission: Bool = false
    public var isGlobalTapActive: Bool = false
    public var isHUDVisible: Bool = true
    public var isHUDClickThrough: Bool = false
    public var hudOpacity: Double = 0.42

    // Bind recording helper for the Bind Editor
    public var isRecordingBind: Bool = false
    public var recordedComboDraft: String = ""

    // Raw debug readout for testing binds
    public private(set) var lastEventDebug: String = "Press any key to inspect…"

    public let maxHistoryCount: Int
    private let bindingsFileURL: URL?

    // Maps active non-modifier keyCode -> history item ID so we can record hold duration on keyUp.
    private var openHistoryItemIDs: [UInt16: UUID] = [:]

    public init(maxHistoryCount: Int = 60, bindingsFileURL: URL? = KeyVisualizerStore.defaultBindingsURL()) {
        self.maxHistoryCount = maxHistoryCount
        self.bindingsFileURL = bindingsFileURL
        loadBindings()
    }

    public var captureSource: KeyCaptureSource {
        if isPaused { return .paused }
        return isGlobalTapActive ? .globalEventTap : .localWindowOnly
    }

    public var activeKeyCodes: Set<UInt16> {
        Set(activeKeys.map(\.keyCode))
    }

    public func isKeyCodeActive(_ keyCode: UInt16) -> Bool {
        activeKeys.contains { $0.keyCode == keyCode }
    }

    public var orderedActiveModifiers: [KeyModifier] {
        KeyModifier.displayOrder.filter { activeModifiers.contains($0) }
    }

    public var currentNonModifierKeys: [ActiveKey] {
        activeKeys.filter { !$0.isModifier }
    }

    /// Canonical combo string for the currently held keys, e.g. "⌘+⇧+P" or "⌘+⇧".
    public var currentComboDisplay: String {
        let modSymbols = orderedActiveModifiers.map(\.symbol)
        let keyLabels = currentNonModifierKeys.map(\.displayText)
        let parts = modSymbols + keyLabels
        return parts.joined(separator: "+")
    }

    public var currentBindMatch: BindMapping? {
        let combo = currentComboDisplay
        guard !combo.isEmpty else { return nil }
        return matchingBinding(for: combo)
    }

    public func matchingBinding(for combo: String) -> BindMapping? {
        let normalized = KeyCodeMap.normalizeCombo(combo)
        return bindings.first { KeyCodeMap.normalizeCombo($0.combo) == normalized }
    }

    // MARK: - Event Handling

    public func handleKeyDown(
        keyCode: UInt16,
        modifiers: Set<KeyModifier>,
        characters: String? = nil,
        isRepeat: Bool = false,
        at date: Date = Date()
    ) {
        guard !isPaused else { return }

        let descriptor = KeyCodeMap.descriptor(for: keyCode, fallbackCharacters: characters)
        activeModifiers = modifiers

        let modNames = KeyModifier.displayOrder
            .filter { modifiers.contains($0) }
            .map(\.name)
            .joined(separator: "+")
        let modDebug = modNames.isEmpty ? "none" : modNames
        lastEventDebug = "keyDown • code \(keyCode) (\(descriptor.displayText)) • mods: \(modDebug)\(isRepeat ? " • repeat" : "")"

        // If recording a bind in the Bind Editor, capture the combo and stop recording.
        if isRecordingBind && !descriptor.isModifier {
            let orderedMods = KeyModifier.displayOrder.filter { modifiers.contains($0) }
            recordedComboDraft = KeyCodeMap.formatCombo(modifiers: orderedMods, keyLabel: descriptor.displayText)
            isRecordingBind = false
        }

        // Update active keys
        if let idx = activeKeys.firstIndex(where: { $0.keyCode == keyCode }) {
            if isRepeat {
                activeKeys[idx].repeatCount += 1
            }
        } else {
            activeKeys.append(
                ActiveKey(
                    keyCode: keyCode,
                    label: descriptor.label,
                    symbol: descriptor.symbol,
                    isModifier: descriptor.isModifier,
                    pressedAt: date,
                    repeatCount: 0
                )
            )
        }

        // Skip adding key repeats to history tape so holding a key doesn't flood the observer.
        guard !isRepeat else { return }

        // Apply capture filter for history logging
        let hasShortcutModifier = !modifiers.intersection([.command, .control, .option, .function]).isEmpty
        if captureFilter == .shortcutsOnly && !hasShortcutModifier {
            return
        }

        let orderedMods = KeyModifier.displayOrder.filter { modifiers.contains($0) }
        let combo = KeyCodeMap.formatCombo(modifiers: orderedMods, keyLabel: descriptor.displayText)
        let bind = matchingBinding(for: combo)

        let item = KeyHistoryItem(
            timestamp: date,
            keyCode: keyCode,
            modifiers: orderedMods,
            keyLabel: descriptor.displayText,
            comboDisplay: combo,
            bindLabel: bind?.label
        )
        history.insert(item, at: 0)
        if history.count > maxHistoryCount {
            history.removeLast(history.count - maxHistoryCount)
        }
        openHistoryItemIDs[keyCode] = item.id
    }

    public func handleKeyUp(
        keyCode: UInt16,
        modifiers: Set<KeyModifier>,
        at date: Date = Date()
    ) {
        guard !isPaused else { return }

        activeModifiers = modifiers
        if let idx = activeKeys.firstIndex(where: { $0.keyCode == keyCode }) {
            let pressedAt = activeKeys[idx].pressedAt
            let duration = max(0, date.timeIntervalSince(pressedAt))
            activeKeys.remove(at: idx)

            if let historyID = openHistoryItemIDs.removeValue(forKey: keyCode),
               let histIdx = history.firstIndex(where: { $0.id == historyID }) {
                history[histIdx].holdDuration = duration
            }
        }
    }

    public func handleFlagsChanged(
        keyCode: UInt16,
        modifiers: Set<KeyModifier>,
        at date: Date = Date()
    ) {
        guard !isPaused else { return }

        activeModifiers = modifiers
        let descriptor = KeyCodeMap.descriptor(for: keyCode)

        if let mod = KeyCodeMap.modifierKeyCodes[keyCode] {
            let isNowPressed = modifiers.contains(mod)
            if isNowPressed {
                if !activeKeys.contains(where: { $0.keyCode == keyCode }) {
                    activeKeys.append(
                        ActiveKey(
                            keyCode: keyCode,
                            label: descriptor.label,
                            symbol: descriptor.symbol,
                            isModifier: true,
                            pressedAt: date
                        )
                    )
                }
                lastEventDebug = "flagsChanged • \(descriptor.label) (\(mod.symbol)) down • code \(keyCode)"
            } else {
                activeKeys.removeAll { $0.keyCode == keyCode }
                lastEventDebug = "flagsChanged • \(descriptor.label) (\(mod.symbol)) up • code \(keyCode)"
            }
        } else {
            // Reconcile all modifier keys against the current modifier set
            activeKeys.removeAll { key in
                guard key.isModifier, let mod = KeyCodeMap.modifierKeyCodes[key.keyCode] else { return false }
                return !modifiers.contains(mod)
            }
        }
    }

    public func clearActiveKeys() {
        activeKeys.removeAll()
        activeModifiers.removeAll()
        openHistoryItemIDs.removeAll()
    }

    public func clearHistory() {
        history.removeAll()
        openHistoryItemIDs.removeAll()
    }

    // MARK: - Bindings Management

    public func addOrUpdateBinding(combo: String, label: String, note: String = "") {
        let normalized = KeyCodeMap.normalizeCombo(combo)
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, !trimmedLabel.isEmpty else { return }

        if let idx = bindings.firstIndex(where: { KeyCodeMap.normalizeCombo($0.combo) == normalized }) {
            bindings[idx].combo = normalized
            bindings[idx].label = trimmedLabel
            bindings[idx].note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            bindings.append(
                BindMapping(
                    combo: normalized,
                    label: trimmedLabel,
                    note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            )
        }
        saveBindings()
    }

    public func removeBinding(id: UUID) {
        bindings.removeAll { $0.id == id }
        saveBindings()
    }

    public func resetSampleBindings() {
        bindings = Self.defaultSampleBindings
        saveBindings()
    }

    private func loadBindings() {
        guard let url = bindingsFileURL,
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([BindMapping].self, from: data) else {
            bindings = Self.defaultSampleBindings
            return
        }
        bindings = decoded
    }

    private func saveBindings() {
        guard let url = bindingsFileURL else { return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(bindings)
            try data.write(to: url, options: .atomic)
        } catch {
            // Non-fatal: keep in-memory bindings even if disk write fails.
        }
    }

    public static func defaultBindingsURL() -> URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("KeyMe", isDirectory: true)
            .appendingPathComponent("bindings.json")
    }

    public static let defaultSampleBindings: [BindMapping] = [
        BindMapping(combo: "⌘+K", label: "Command Palette", note: "Quick action / search"),
        BindMapping(combo: "⌘+⇧+P", label: "All Commands", note: "Open command menu"),
        BindMapping(combo: "⌘+Space", label: "Spotlight", note: "System launcher"),
        BindMapping(combo: "⌃+C", label: "Interrupt", note: "Cancel running process"),
        BindMapping(combo: "W", label: "Move Forward", note: "WASD movement"),
        BindMapping(combo: "A", label: "Move Left", note: "WASD movement"),
        BindMapping(combo: "S", label: "Move Back", note: "WASD movement"),
        BindMapping(combo: "D", label: "Move Right", note: "WASD movement"),
        BindMapping(combo: "Space", label: "Jump / Confirm", note: "Primary action")
    ]
}
