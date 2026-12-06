import KeyMeCore
import SwiftUI

private struct BoardKeySpec: Identifiable {
    let id: String
    let keyCode: UInt16
    let label: String
    let subtext: String?
    let widthUnits: CGFloat
    let isModifier: Bool

    init(
        _ keyCode: UInt16,
        _ label: String,
        subtext: String? = nil,
        width: CGFloat = 1.0,
        isModifier: Bool = false
    ) {
        self.id = "\(keyCode)-\(label)"
        self.keyCode = keyCode
        self.label = label
        self.subtext = subtext
        self.widthUnits = width
        self.isModifier = isModifier
    }
}

struct KeyboardMapView: View {
    let store: KeyVisualizerStore

    private let unitWidth: CGFloat = 38
    private let keySpacing: CGFloat = 5

    private static let rows: [[BoardKeySpec]] = [
        // Row 0: Function row
        [
            BoardKeySpec(53, "esc", width: 1.3),
            BoardKeySpec(122, "F1"),
            BoardKeySpec(120, "F2"),
            BoardKeySpec(99, "F3"),
            BoardKeySpec(118, "F4"),
            BoardKeySpec(96, "F5"),
            BoardKeySpec(97, "F6"),
            BoardKeySpec(98, "F7"),
            BoardKeySpec(100, "F8"),
            BoardKeySpec(101, "F9"),
            BoardKeySpec(109, "F10"),
            BoardKeySpec(103, "F11"),
            BoardKeySpec(111, "F12"),
            BoardKeySpec(117, "⌦", width: 1.3)
        ],
        // Row 1: Number row
        [
            BoardKeySpec(50, "`"),
            BoardKeySpec(18, "1"),
            BoardKeySpec(19, "2"),
            BoardKeySpec(20, "3"),
            BoardKeySpec(21, "4"),
            BoardKeySpec(23, "5"),
            BoardKeySpec(22, "6"),
            BoardKeySpec(26, "7"),
            BoardKeySpec(28, "8"),
            BoardKeySpec(25, "9"),
            BoardKeySpec(29, "0"),
            BoardKeySpec(27, "-"),
            BoardKeySpec(24, "="),
            BoardKeySpec(51, "⌫", width: 1.8)
        ],
        // Row 2: QWERTY
        [
            BoardKeySpec(48, "⇥", width: 1.5, isModifier: true),
            BoardKeySpec(12, "Q"),
            BoardKeySpec(13, "W"),
            BoardKeySpec(14, "E"),
            BoardKeySpec(15, "R"),
            BoardKeySpec(17, "T"),
            BoardKeySpec(16, "Y"),
            BoardKeySpec(32, "U"),
            BoardKeySpec(34, "I"),
            BoardKeySpec(31, "O"),
            BoardKeySpec(35, "P"),
            BoardKeySpec(33, "["),
            BoardKeySpec(30, "]"),
            BoardKeySpec(42, "\\", width: 1.3)
        ],
        // Row 3: ASDF
        [
            BoardKeySpec(57, "⇪", width: 1.75, isModifier: true),
            BoardKeySpec(0, "A"),
            BoardKeySpec(1, "S"),
            BoardKeySpec(2, "D"),
            BoardKeySpec(3, "F"),
            BoardKeySpec(5, "G"),
            BoardKeySpec(4, "H"),
            BoardKeySpec(38, "J"),
            BoardKeySpec(40, "K"),
            BoardKeySpec(37, "L"),
            BoardKeySpec(41, ";"),
            BoardKeySpec(39, "'"),
            BoardKeySpec(36, "↩", width: 2.05, isModifier: true)
        ],
        // Row 4: ZXCV
        [
            BoardKeySpec(56, "⇧", subtext: "L", width: 2.25, isModifier: true),
            BoardKeySpec(6, "Z"),
            BoardKeySpec(7, "X"),
            BoardKeySpec(8, "C"),
            BoardKeySpec(9, "V"),
            BoardKeySpec(11, "B"),
            BoardKeySpec(45, "N"),
            BoardKeySpec(46, "M"),
            BoardKeySpec(43, ","),
            BoardKeySpec(47, "."),
            BoardKeySpec(44, "/"),
            BoardKeySpec(60, "⇧", subtext: "R", width: 2.55, isModifier: true)
        ],
        // Row 5: Bottom modifiers + Space + Arrows
        [
            BoardKeySpec(63, "fn", width: 1.0, isModifier: true),
            BoardKeySpec(59, "⌃", width: 1.05, isModifier: true),
            BoardKeySpec(58, "⌥", width: 1.05, isModifier: true),
            BoardKeySpec(55, "⌘", width: 1.35, isModifier: true),
            BoardKeySpec(49, "Space", width: 5.1),
            BoardKeySpec(54, "⌘", width: 1.35, isModifier: true),
            BoardKeySpec(61, "⌥", width: 1.05, isModifier: true),
            BoardKeySpec(123, "←", width: 0.9),
            BoardKeySpec(126, "↑", width: 0.9),
            BoardKeySpec(125, "↓", width: 0.9),
            BoardKeySpec(124, "→", width: 0.9)
        ]
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Keyboard Map", systemImage: "rectangle.grid.3x2")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                HStack(spacing: 12) {
                    legendDot(color: .accentColor, label: "Pressed")
                    legendDot(color: .orange, label: "Mapped Bind")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            VStack(spacing: keySpacing) {
                ForEach(Array(Self.rows.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: keySpacing) {
                        ForEach(row) { spec in
                            let isPressed = store.isKeyCodeActive(spec.keyCode)
                            let hasSingleKeyBind = store.matchingBinding(for: spec.label) != nil
                            KeycapView(
                                text: spec.label,
                                subtext: spec.subtext,
                                isPressed: isPressed,
                                isModifier: spec.isModifier,
                                hasBind: hasSingleKeyBind,
                                style: .board
                            )
                            .frame(width: spec.widthUnits * unitWidth + max(0, spec.widthUnits - 1) * keySpacing)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.black.opacity(0.06))
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(nsColor: .windowBackgroundColor).opacity(0.65))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
        )
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(label)
        }
    }
}
