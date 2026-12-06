import KeyMeCore
import SwiftUI

struct BindEditorView: View {
    @Bindable var store: KeyVisualizerStore

    @State private var comboInput: String = ""
    @State private var labelInput: String = ""
    @State private var noteInput: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Bind Labels", systemImage: "tag")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Reset Samples") {
                    store.resetSampleBindings()
                }
                .buttonStyle(.borderless)
                .font(.caption)
            }

            // Add / Record form
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    TextField("Combo (e.g. cmd+k or W)", text: $comboInput)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        store.isRecordingBind.toggle()
                    } label: {
                        Label(
                            store.isRecordingBind ? "Press Key…" : "Record",
                            systemImage: store.isRecordingBind ? "record.circle.fill" : "record.circle"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(store.isRecordingBind ? .red : .accentColor)
                }

                HStack(spacing: 8) {
                    TextField("Bind Name (e.g. Command Palette)", text: $labelInput)
                        .textFieldStyle(.roundedBorder)

                    TextField("Note (optional)", text: $noteInput)
                        .textFieldStyle(.roundedBorder)

                    Button("Save") {
                        store.addOrUpdateBinding(combo: comboInput, label: labelInput, note: noteInput)
                        comboInput = ""
                        labelInput = ""
                        noteInput = ""
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(
                        comboInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        labelInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
            }
            .onChange(of: store.recordedComboDraft) { _, newValue in
                if !newValue.isEmpty {
                    comboInput = newValue
                    store.recordedComboDraft = ""
                }
            }

            // Existing bindings list
            if store.bindings.isEmpty {
                Text("No bind labels configured yet.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 16)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(store.bindings) { binding in
                            HStack(spacing: 8) {
                                Text(binding.combo)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(Color.primary.opacity(0.08))
                                    )

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(binding.label)
                                        .font(.subheadline.weight(.medium))
                                    if !binding.note.isEmpty {
                                        Text(binding.note)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                Button {
                                    store.removeBinding(id: binding.id)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.borderless)
                                .help("Remove bind")
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.primary.opacity(0.035))
                            )
                        }
                    }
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
}
