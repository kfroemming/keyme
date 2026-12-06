import Foundation
import Testing
@testable import KeyMeCore

@Suite("KeyMeCore Tests")
struct KeyMeCoreTests {
    @Test("KeyCodeMap resolves standard keys and modifiers")
    func keyCodeLookup() {
        #expect(KeyCodeMap.descriptor(for: 0).label == "A")
        #expect(KeyCodeMap.descriptor(for: 49).displayText == "Space")
        #expect(KeyCodeMap.descriptor(for: 36).displayText == "↩")
        #expect(KeyCodeMap.descriptor(for: 55).symbol == "⌘")
        #expect(KeyCodeMap.descriptor(for: 55).isModifier == true)
        #expect(KeyCodeMap.descriptor(for: 999, fallbackCharacters: "x").label == "X")
    }

    @Test("Combo normalization produces canonical macOS order")
    func comboNormalization() {
        #expect(KeyCodeMap.normalizeCombo("cmd + shift + p") == "⇧+⌘+P")
        #expect(KeyCodeMap.normalizeCombo("ctrl+opt+cmd+space") == "⌃+⌥+⌘+Space")
        #expect(KeyCodeMap.normalizeCombo("w") == "W")
    }

    @MainActor
    @Test("Store tracks keyDown, bind match, and keyUp hold duration")
    func storeKeyDownUpAndBindMatch() {
        let store = KeyVisualizerStore(bindingsFileURL: nil)
        let t0 = Date(timeIntervalSince1970: 1000)
        let t1 = Date(timeIntervalSince1970: 1000.25)

        // Press Cmd+K (keyCode 40 = K)
        store.handleKeyDown(keyCode: 40, modifiers: [.command], characters: "k", at: t0)

        #expect(store.activeKeys.count == 1)
        #expect(store.currentComboDisplay == "⌘+K")
        #expect(store.currentBindMatch?.label == "Command Palette")
        #expect(store.history.count == 1)
        #expect(store.history.first?.bindLabel == "Command Palette")
        #expect(store.history.first?.holdDuration == nil)

        store.handleKeyUp(keyCode: 40, modifiers: [.command], at: t1)

        #expect(store.activeKeys.isEmpty)
        #expect(store.history.first?.holdDuration == 0.25)
    }

    @MainActor
    @Test("Store ignores repeats in history and increments repeatCount")
    func storeRepeatHandling() {
        let store = KeyVisualizerStore(bindingsFileURL: nil)
        store.handleKeyDown(keyCode: 13, modifiers: [], characters: "w", isRepeat: false)
        store.handleKeyDown(keyCode: 13, modifiers: [], characters: "w", isRepeat: true)
        store.handleKeyDown(keyCode: 13, modifiers: [], characters: "w", isRepeat: true)

        #expect(store.history.count == 1)
        #expect(store.activeKeys.first?.repeatCount == 2)
    }

    @MainActor
    @Test("ShortcutsOnly filter skips plain key presses")
    func shortcutsOnlyFilter() {
        let store = KeyVisualizerStore(bindingsFileURL: nil)
        store.captureFilter = .shortcutsOnly

        // Plain 'A' is active visually, but skipped from shortcut history
        store.handleKeyDown(keyCode: 0, modifiers: [], characters: "a")
        #expect(store.history.isEmpty)

        // Cmd+K is recorded
        store.handleKeyDown(keyCode: 40, modifiers: [.command], characters: "k")
        #expect(store.history.count == 1)
        #expect(store.history.first?.comboDisplay == "⌘+K")
    }

    @MainActor
    @Test("Bind recording captures next non-modifier combo")
    func bindRecording() {
        let store = KeyVisualizerStore(bindingsFileURL: nil)
        store.isRecordingBind = true

        // Pressing modifier alone does not finish recording
        store.handleFlagsChanged(keyCode: 55, modifiers: [.command])
        #expect(store.isRecordingBind == true)

        // Pressing P with Cmd+Shift finishes recording
        store.handleKeyDown(keyCode: 35, modifiers: [.command, .shift], characters: "p")
        #expect(store.isRecordingBind == false)
        #expect(store.recordedComboDraft == "⇧+⌘+P")
    }

    @MainActor
    @Test("Pause clears active keys and ignores incoming events")
    func pauseBehavior() {
        let store = KeyVisualizerStore(bindingsFileURL: nil)
        store.handleKeyDown(keyCode: 13, modifiers: [], characters: "w")
        #expect(store.activeKeys.count == 1)

        store.isPaused = true
        #expect(store.activeKeys.isEmpty)
        #expect(store.captureSource == .paused)

        store.handleKeyDown(keyCode: 0, modifiers: [], characters: "a")
        #expect(store.activeKeys.isEmpty)
        #expect(store.history.count == 1) // Only the pre-pause 'W'
    }
}
