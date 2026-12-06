import AppKit
import KeyMeCore
import SwiftUI

@MainActor
final class AppState {
    let store: KeyVisualizerStore
    let monitor: GlobalKeyMonitor
    let hudController: HUDWindowController

    init() {
        let store = KeyVisualizerStore()
        let monitor = GlobalKeyMonitor(store: store)
        let hudController = HUDWindowController(store: store) {
            monitor.requestAccessibilityPermission()
        }
        self.store = store
        self.monitor = monitor
        self.hudController = hudController
    }

    func start() {
        NSApplication.shared.setActivationPolicy(.accessory)
        monitor.start()
        hudController.setVisible(store.isHUDVisible)
    }
}

@MainActor
final class KeyMeAppDelegate: NSObject, NSApplicationDelegate {
    let appState = AppState()

    func applicationDidFinishLaunching(_ notification: Notification) {
        appState.start()
    }
}

@main
struct KeyMeApp: App {
    @NSApplicationDelegateAdaptor(KeyMeAppDelegate.self) private var appDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        MenuBarExtra("KeyMe", systemImage: appDelegate.appState.store.isPaused ? "keyboard.badge.ellipsis" : "keyboard") {
            let store = appDelegate.appState.store
            let monitor = appDelegate.appState.monitor
            let hud = appDelegate.appState.hudController

            Text("Status: \(store.captureSource.rawValue)")
            Divider()

            Toggle("Show Overlay", isOn: Binding(
                get: { store.isHUDVisible },
                set: { newValue in
                    store.isHUDVisible = newValue
                    hud.setVisible(newValue)
                }
            ))

            Toggle("Click-Through Overlay", isOn: Binding(
                get: { store.isHUDClickThrough },
                set: { newValue in
                    store.isHUDClickThrough = newValue
                    hud.setClickThrough(newValue)
                }
            ))

            Button(store.isPaused ? "Resume Capture" : "Pause Capture") {
                store.isPaused.toggle()
            }

            Divider()

            Picker("Overlay Opacity", selection: Binding(
                get: { store.hudOpacity },
                set: { store.hudOpacity = $0 }
            )) {
                Text("Light (30%)").tag(0.30)
                Text("Balanced (42%)").tag(0.42)
                Text("Medium (60%)").tag(0.60)
                Text("Dark (80%)").tag(0.80)
            }

            Picker("Capture Filter", selection: Binding(
                get: { store.captureFilter },
                set: { store.captureFilter = $0 }
            )) {
                ForEach(CaptureFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }

            Button("Edit Bind Labels…") {
                NSApplication.shared.activate(ignoringOtherApps: true)
                openWindow(id: "binds")
            }

            Button("Clear History") {
                store.clearHistory()
            }

            if !store.hasAccessibilityPermission {
                Divider()
                Button("Enable Global Capture…") {
                    monitor.requestAccessibilityPermission()
                }
                Button("Open Accessibility Settings…") {
                    monitor.openAccessibilitySettings()
                }
            }

            Divider()
            Button("Quit KeyMe") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }

        Window("KeyMe — Bind Labels", id: "binds") {
            BindEditorView(store: appDelegate.appState.store)
                .frame(minWidth: 460, minHeight: 380)
                .padding(12)
        }
        .defaultSize(width: 500, height: 420)
    }
}
