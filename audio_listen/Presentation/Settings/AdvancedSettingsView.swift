import SwiftUI

struct AdvancedSettingsView: View {
    private let instrument: Instrument
    private let store: TuningStore

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notation: NotationSettings
    @State private var tunings: [Tuning]
    @State private var selectedTuningID: String
    @State private var isAddingTuning = false
    @State private var addingFailure: String?

    private static let tuningColumns = [GridItem(.flexible(), spacing: Spacing.small), GridItem(.flexible(), spacing: Spacing.small)]

    init(instrument: Instrument, store: TuningStore) {
        self.instrument = instrument
        self.store = store
        _tunings = State(initialValue: store.tunings(for: instrument))
        _selectedTuningID = State(initialValue: store.selectedTuning(for: instrument).id)
    }

    var body: some View {
        Group {
            if isAddingTuning {
                TuningEditorView(
                    instrument: instrument,
                    listedTunings: tunings,
                    failure: addingFailure,
                    onSave: add,
                    onCancel: { isAddingTuning = false }
                )
            } else {
                tuningList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-settings") }
    }

    private var tuningList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                HStack(spacing: Spacing.medium) {
                    Text("Advanced")
                        .screenTitleStyle()
                    Spacer(minLength: 0)
                    Button {
                        addingFailure = nil
                        isAddingTuning = true
                    } label: {
                        Label("Add tuning", systemImage: "plus")
                    }
                    .buttonStyle(.sticker(.quiet))
                    Button("Done") { dismiss() }
                        .buttonStyle(.sticker)
                }
                VStack(alignment: .leading, spacing: Spacing.small) {
                    HStack(spacing: Spacing.medium) {
                        Text("\(instrument.name) tuning")
                            .eyebrowStyle()
                            .fixedSize()
                            .padding(.leading, Spacing.large)
                        Spacer(minLength: 0)
                        Text("Each tuning keeps its own progress, belt and Path. Switching resets nothing.")
                            .font(Typeface.caption)
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(Typeface.tightFitScale)
                            .padding(.horizontal, Spacing.medium)
                            .padding(.vertical, Spacing.xSmall)
                            .background(Palette.paper, in: .capsule)
                    }
                    LazyVGrid(columns: Self.tuningColumns, spacing: Spacing.small) {
                        ForEach(tunings) { tuning in
                            TuningRow(
                                tuning: tuning,
                                notes: openNotes(of: tuning),
                                isSelected: tuning.id == selectedTuningID,
                                onSelect: { select(tuning) },
                                onDelete: tuning.isCustom ? { delete(tuning) } : nil
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.large)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollRestingOnLaunchGrid()
        .sensoryFeedback(.selection, trigger: selectedTuningID)
    }

    private func openNotes(of tuning: Tuning) -> String {
        instrument.retuned(to: tuning).stringsByPitch
            .map { $0.note.displayName(style: notation.style) }
            .joined(separator: " ")
    }

    private func select(_ tuning: Tuning) {
        store.select(tuning, for: instrument)
        reload()
    }

    private func delete(_ tuning: Tuning) {
        store.delete(tuning, for: instrument)
        reload()
    }

    private func add(openMidiNumbers: [Int]) {
        do {
            let added = try store.addCustomTuning(openMidiNumbers: openMidiNumbers, for: instrument)
            store.select(added, for: instrument)
            reload()
            isAddingTuning = false
        } catch let error as TuningError {
            addingFailure = error.explanation
        } catch {
            addingFailure = "This tuning could not be added: \(error.localizedDescription)"
        }
    }

    private func reload() {
        tunings = store.tunings(for: instrument)
        selectedTuningID = store.selectedTuning(for: instrument).id
    }
}

extension TuningError {
    var explanation: String {
        switch self {
        case .wrongStringCount(let expected, let actual):
            "This tuning has \(actual) notes and the instrument has \(expected) strings."
        case .outOfRange(let string):
            "String \(string) is more than an octave from standard, or too low to hear."
        case .alreadyListed(let name):
            "Already in the list as \(name)."
        }
    }
}

private struct TuningRow: View {
    let tuning: Tuning
    let notes: String
    let isSelected: Bool
    let onSelect: () -> Void
    let onDelete: (() -> Void)?

    var body: some View {
        HStack(spacing: Spacing.small) {
            Button(action: onSelect) {
                HStack(spacing: Spacing.small) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(Typeface.stat)
                        .foregroundStyle(isSelected ? Palette.accent : Palette.inkFaint)
                    VStack(alignment: .leading, spacing: Spacing.hairline) {
                        Text(tuning.name)
                            .font(Typeface.sectionTitle)
                            .foregroundStyle(Palette.ink)
                        Text(notes)
                            .font(Typeface.caption)
                            .foregroundStyle(Palette.inkSoft)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: Sizing.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(tuning.name)
            .accessibilityValue(notes)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            if let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(Typeface.control)
                        .foregroundStyle(Palette.accent)
                        .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete \(tuning.name)")
            }
        }
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.xSmall)
        .paperPanel()
    }
}

struct AdvancedSettingsRow: View {
    let instrument: Instrument
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: Spacing.medium) {
                VStack(alignment: .leading, spacing: Spacing.hairline) {
                    Text("Advanced")
                        .font(Typeface.sectionTitle)
                        .foregroundStyle(Palette.ink)
                    Text("Tuning: \(instrument.tuningName ?? Tunings.standard(for: instrument).name)")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Typeface.control)
                    .foregroundStyle(Palette.accent)
            }
            .padding(.horizontal, Spacing.small)
            .padding(Spacing.medium)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .paperPanel()
    }
}

private struct AdvancedSettingsPresentation: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
        content.fullScreenCover(isPresented: $isPresented) { page }
        #else
        content.sheet(isPresented: $isPresented) { page }
        #endif
    }

    private var page: some View {
        AdvancedSettingsView(instrument: SelectedInstrumentStore().selectedFamily, store: TuningStore())
    }
}

extension View {
    func advancedSettings(isPresented: Binding<Bool>) -> some View {
        modifier(AdvancedSettingsPresentation(isPresented: isPresented))
    }
}
