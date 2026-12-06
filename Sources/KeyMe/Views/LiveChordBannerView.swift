import KeyMeCore
import SwiftUI

struct LiveChordBannerView: View {
    let store: KeyVisualizerStore

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label("Live Input", systemImage: "keyboard")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                if !store.activeKeys.isEmpty {
                    Text("\(store.activeKeys.count) \(store.activeKeys.count == 1 ? "key" : "keys") held")
                        .font(.caption.monospacedDigit())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.accentColor.opacity(0.15)))
                        .foregroundStyle(Color.accentColor)
                }
            }

            if store.isPaused {
                pausedBanner
            } else if store.activeKeys.isEmpty {
                idleBanner
            } else {
                activeKeysBanner
            }

            HStack {
                Text(store.lastEventDebug)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
            }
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

    private var pausedBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "pause.circle.fill")
                .font(.title2)
                .foregroundStyle(.orange)
            Text("Key capture is paused")
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 74)
    }

    private var idleBanner: some View {
        VStack(spacing: 4) {
            if let latest = store.history.first {
                HStack(spacing: 8) {
                    Text("Last:")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    Text(latest.comboDisplay)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                    if let bind = latest.bindLabel {
                        bindBadge(bind)
                    }
                }
                Text("Press any key or shortcut to illustrate it")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } else {
                Text("Press any key or shortcut…")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 74)
    }

    private var activeKeysBanner: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                let mods = store.orderedActiveModifiers
                let keys = store.currentNonModifierKeys

                ForEach(Array(mods.enumerated()), id: \.offset) { index, mod in
                    KeycapView(text: mod.symbol, isPressed: true, isModifier: true, style: .hero)
                    if index < mods.count - 1 || !keys.isEmpty {
                        plusSeparator
                    }
                }

                ForEach(Array(keys.enumerated()), id: \.element.id) { index, key in
                    KeycapView(text: key.displayText, isPressed: true, isModifier: false, style: .hero)
                    if index < keys.count - 1 {
                        plusSeparator
                    }
                }
            }

            if let match = store.currentBindMatch {
                HStack(spacing: 6) {
                    bindBadge(match.label)
                    if !match.note.isEmpty {
                        Text(match.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 74)
    }

    private var plusSeparator: some View {
        Text("+")
            .font(.title2.weight(.bold))
            .foregroundStyle(.secondary)
    }

    private func bindBadge(_ label: String) -> some View {
        Label(label, systemImage: "tag.fill")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.orange.opacity(0.18)))
            .foregroundStyle(Color.orange)
    }
}
