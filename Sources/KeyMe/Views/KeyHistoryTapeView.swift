import KeyMeCore
import SwiftUI

struct KeyHistoryTapeView: View {
    @Bindable var store: KeyVisualizerStore

    private static let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss.S"
        return df
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Key History", systemImage: "clock.arrow.circlepath")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                Picker("Filter", selection: $store.captureFilter) {
                    ForEach(CaptureFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 210)

                Button {
                    store.clearHistory()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .help("Clear key history")
                .disabled(store.history.isEmpty)
            }

            if store.history.isEmpty {
                VStack(spacing: 6) {
                    Text("No recorded keystrokes yet")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("Each key press or shortcut will appear here with its bind label and hold duration.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 24)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(store.history) { item in
                            historyRow(item)
                        }
                    }
                    .padding(.vertical, 2)
                }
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

    private func historyRow(_ item: KeyHistoryItem) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(item.modifiers, id: \.self) { mod in
                    KeycapView(text: mod.symbol, isPressed: false, isModifier: true, style: .pill)
                }
                KeycapView(text: item.keyLabel, isPressed: false, isModifier: false, style: .pill)
            }

            if let bindLabel = item.bindLabel {
                Text(bindLabel)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.orange.opacity(0.16)))
                    .foregroundStyle(Color.orange)
                    .lineLimit(1)
            }

            Spacer()

            if let duration = item.holdDuration {
                Text(String(format: "%.0f ms", duration * 1000))
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
            } else {
                Text("held")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.accentColor)
            }

            Text(Self.timeFormatter.string(from: item.timestamp))
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.035))
        )
    }
}
