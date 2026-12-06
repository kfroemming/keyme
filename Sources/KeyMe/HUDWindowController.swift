import AppKit
import KeyMeCore
import SwiftUI

@MainActor
final class HUDWindowController {
    private var panel: NSPanel?
    private let store: KeyVisualizerStore
    private let onRequestAccessibility: () -> Void

    init(store: KeyVisualizerStore, onRequestAccessibility: @escaping () -> Void) {
        self.store = store
        self.onRequestAccessibility = onRequestAccessibility
    }

    func setVisible(_ visible: Bool) {
        if visible {
            show()
        } else {
            panel?.orderOut(nil)
        }
    }

    func setClickThrough(_ clickThrough: Bool) {
        panel?.ignoresMouseEvents = clickThrough
    }

    private func show() {
        if panel == nil {
            createPanel()
        }
        panel?.ignoresMouseEvents = store.isHUDClickThrough
        panel?.orderFrontRegardless()
    }

    private func createPanel() {
        let hostingView = NSHostingView(
            rootView: HUDOverlayView(
                store: store,
                onRequestAccessibility: onRequestAccessibility
            )
        )
        hostingView.setFrameSize(hostingView.fittingSize)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 260, height: 96),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.contentView = hostingView

        // Position near bottom-center of main screen
        if let screen = NSScreen.main {
            let visibleFrame = screen.visibleFrame
            let x = visibleFrame.midX - panel.frame.width / 2
            let y = visibleFrame.minY + 48
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }

        self.panel = panel
    }
}
