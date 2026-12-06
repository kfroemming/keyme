import KeyMeCore
import SwiftUI

struct HUDOverlayView: View {
    let store: KeyVisualizerStore
    var onRequestAccessibility: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 6) {
            if store.isPaused {
                HStack(spacing: 6) {
                    Image(systemName: "pause.circle.fill")
                        .foregroundStyle(.orange)
                    Text("Paused")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(.vertical, 6)
            } else if !store.activeKeys.isEmpty {
                VStack(spacing: 5) {
                    HStack(spacing: 5) {
                        let mods = store.orderedActiveModifiers
                        let keys = store.currentNonModifierKeys

                        ForEach(Array(mods.enumerated()), id: \.offset) { index, mod in
                            hudKeycap(mod.symbol, isModifier: true)
                            if index < mods.count - 1 || !keys.isEmpty {
                                Text("+")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                        }

                        ForEach(Array(keys.enumerated()), id: \.element.id) { index, key in
                            hudKeycap(key.displayText, isModifier: false)
                            if index < keys.count - 1 {
                                Text("+")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white.opacity(0.55))
                            }
                        }
                    }

                    if let match = store.currentBindMatch {
                        Label(match.label, systemImage: "tag.fill")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.orange.opacity(0.28)))
                            .foregroundStyle(Color.orange)
                    }
                }
            } else if let latest = store.history.first {
                HStack(spacing: 8) {
                    Text(latest.comboDisplay)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                    if let bind = latest.bindLabel {
                        Text(bind)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.orange.opacity(0.22)))
                            .foregroundStyle(Color.orange.opacity(0.9))
                    }
                }
                .padding(.vertical, 4)
            } else {
                Text("Listening…")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.vertical, 6)
            }

            // Recent mini-trail
            if !store.history.isEmpty && !store.isPaused {
                HStack(spacing: 5) {
                    ForEach(store.history.prefix(4)) { item in
                        Text(item.comboDisplay)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.white.opacity(0.11)))
                            .foregroundStyle(.white.opacity(0.72))
                    }
                }
            }

            if !store.hasAccessibilityPermission && !store.isHUDClickThrough {
                Button {
                    onRequestAccessibility?()
                } label: {
                    Label("Enable Global Keys", systemImage: "lock.shield")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.orange.opacity(0.24)))
                        .foregroundStyle(Color.orange)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minWidth: 200, maxWidth: 480)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(store.hudOpacity))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
        .padding(6)
    }

    private func hudKeycap(_ text: String, isModifier: Bool) -> some View {
        Text(text)
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(minWidth: 36, minHeight: 36)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(isModifier ? Color.white.opacity(0.18) : Color.accentColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
            )
    }
}
