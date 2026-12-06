import AppKit
@preconcurrency import ApplicationServices
import Foundation

@MainActor
public final class GlobalKeyMonitor {
    private let store: KeyVisualizerStore
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var localMonitor: Any?
    private var globalNSEventMonitor: Any?
    private var permissionPollTimer: Timer?

    public init(store: KeyVisualizerStore) {
        self.store = store
    }

    public func start() {
        refreshPermissionsAndStartTap(promptIfNeeded: false)
        if !store.isGlobalTapActive {
            startLocalMonitorIfNeeded()
        }
        startPermissionPolling()
    }

    public func stop() {
        permissionPollTimer?.invalidate()
        permissionPollTimer = nil
        stopGlobalTap()
        stopGlobalNSEventMonitor()
        stopLocalMonitor()
    }

    public func requestAccessibilityPermission() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        _ = CGRequestListenEventAccess()
        refreshPermissionsAndStartTap(promptIfNeeded: false)
    }

    public func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    public func refreshPermissionsAndStartTap(promptIfNeeded: Bool = false) {
        let axTrusted: Bool
        if promptIfNeeded {
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            axTrusted = AXIsProcessTrustedWithOptions(options)
        } else {
            axTrusted = AXIsProcessTrusted()
        }
        let listenTrusted = CGPreflightListenEventAccess()
        let trusted = axTrusted || listenTrusted

        store.hasAccessibilityPermission = trusted

        if trusted {
            if eventTap == nil {
                startGlobalTap()
            }
            if store.isGlobalTapActive {
                stopLocalMonitor()
                stopGlobalNSEventMonitor()
            } else {
                // If CGEventTap couldn't be created, fall back to NSEvent global + local monitors.
                startGlobalNSEventMonitorIfNeeded()
                startLocalMonitorIfNeeded()
            }
        } else {
            stopGlobalTap()
            stopGlobalNSEventMonitor()
            startLocalMonitorIfNeeded()
        }
    }

    private func startPermissionPolling() {
        permissionPollTimer?.invalidate()
        permissionPollTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let trusted = AXIsProcessTrusted() || CGPreflightListenEventAccess()
                if trusted != self.store.hasAccessibilityPermission || (trusted && !self.store.isGlobalTapActive) {
                    self.refreshPermissionsAndStartTap(promptIfNeeded: false)
                }
            }
        }
    }

    private func startGlobalTap() {
        guard eventTap == nil else { return }

        let mask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue)

        let userInfo = Unmanaged.passUnretained(self).toOpaque()

        // Prefer .defaultTap (gated by Accessibility) and fall back to .listenOnly (gated by Input Monitoring).
        let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: GlobalKeyMonitor.eventTapCallback,
            userInfo: userInfo
        ) ?? CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(mask),
            callback: GlobalKeyMonitor.eventTapCallback,
            userInfo: userInfo
        )

        guard let tap else {
            store.isGlobalTapActive = false
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        self.eventTap = tap
        self.runLoopSource = source
        self.store.isGlobalTapActive = true
        stopLocalMonitor()
        stopGlobalNSEventMonitor()
    }

    private func stopGlobalTap() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        store.isGlobalTapActive = false
    }

    private func startGlobalNSEventMonitorIfNeeded() {
        guard globalNSEventMonitor == nil else { return }
        globalNSEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { [weak self] event in
            Task { @MainActor [weak self] in
                self?.handleNSEvent(event)
            }
        }
    }

    private func stopGlobalNSEventMonitor() {
        if let globalNSEventMonitor {
            NSEvent.removeMonitor(globalNSEventMonitor)
            self.globalNSEventMonitor = nil
        }
    }

    private func startLocalMonitorIfNeeded() {
        guard localMonitor == nil else { return }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { [weak self] event in
            guard let self else { return event }
            self.handleNSEvent(event)
            return event
        }
    }

    private func stopLocalMonitor() {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
    }

    private func handleNSEvent(_ event: NSEvent) {
        let keyCode = UInt16(event.keyCode)
        let modifiers = Self.modifiers(from: event.modifierFlags)

        switch event.type {
        case .keyDown:
            store.handleKeyDown(
                keyCode: keyCode,
                modifiers: modifiers,
                characters: event.charactersIgnoringModifiers,
                isRepeat: event.isARepeat
            )
        case .keyUp:
            store.handleKeyUp(keyCode: keyCode, modifiers: modifiers)
        case .flagsChanged:
            store.handleFlagsChanged(keyCode: keyCode, modifiers: modifiers)
        default:
            break
        }
    }

    private func handleCGEvent(
        type: CGEventType,
        keyCode: UInt16,
        modifiers: Set<KeyModifier>,
        isRepeat: Bool,
        characters: String?
    ) {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }

        switch type {
        case .keyDown:
            store.handleKeyDown(
                keyCode: keyCode,
                modifiers: modifiers,
                characters: characters,
                isRepeat: isRepeat
            )
        case .keyUp:
            store.handleKeyUp(keyCode: keyCode, modifiers: modifiers)
        case .flagsChanged:
            store.handleFlagsChanged(keyCode: keyCode, modifiers: modifiers)
        default:
            break
        }
    }

    private nonisolated static let eventTapCallback: CGEventTapCallBack = { _, type, event, userInfo in
        guard let userInfo else { return Unmanaged.passUnretained(event) }
        let monitor = Unmanaged<GlobalKeyMonitor>.fromOpaque(userInfo).takeUnretainedValue()
        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        let modifiers = GlobalKeyMonitor.modifiers(from: event.flags)
        let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        let characters = type == .keyDown ? NSEvent(cgEvent: event)?.charactersIgnoringModifiers : nil

        // CGEvent tap is attached to CFRunLoopGetMain(), so we are already on the main thread.
        MainActor.assumeIsolated {
            monitor.handleCGEvent(
                type: type,
                keyCode: keyCode,
                modifiers: modifiers,
                isRepeat: isRepeat,
                characters: characters
            )
        }
        return Unmanaged.passUnretained(event)
    }

    private nonisolated static func modifiers(from flags: CGEventFlags) -> Set<KeyModifier> {
        var result: Set<KeyModifier> = []
        if flags.contains(.maskControl) { result.insert(.control) }
        if flags.contains(.maskAlternate) { result.insert(.option) }
        if flags.contains(.maskShift) { result.insert(.shift) }
        if flags.contains(.maskCommand) { result.insert(.command) }
        if flags.contains(.maskSecondaryFn) { result.insert(.function) }
        if flags.contains(.maskAlphaShift) { result.insert(.capsLock) }
        return result
    }

    private static func modifiers(from flags: NSEvent.ModifierFlags) -> Set<KeyModifier> {
        var result: Set<KeyModifier> = []
        if flags.contains(.control) { result.insert(.control) }
        if flags.contains(.option) { result.insert(.option) }
        if flags.contains(.shift) { result.insert(.shift) }
        if flags.contains(.command) { result.insert(.command) }
        if flags.contains(.function) { result.insert(.function) }
        if flags.contains(.capsLock) { result.insert(.capsLock) }
        return result
    }
}
