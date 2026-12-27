import SwiftUI

struct TuningEditorView: View {
    let instrument: Instrument
    let listedTunings: [Tuning]
    let failure: String?
    let onSave: ([Int]) -> Void
    let onCancel: () -> Void

    @EnvironmentObject private var notation: NotationSettings
    @State private var openMidiNumbers: [Int]

    init(instrument: Instrument, listedTunings: [Tuning], failure: String?, onSave: @escaping ([Int]) -> Void, onCancel: @escaping () -> Void) {
        self.instrument = instrument
        self.listedTunings = listedTunings
        self.failure = failure
        self.onSave = onSave
        self.onCancel = onCancel
        _openMidiNumbers = State(initialValue: Tunings.standard(for: instrument).openMidiNumbers)
    }

    private var listedName: String? {
        listedTunings.first { $0.openMidiNumbers == openMidiNumbers }?.name
    }

    private var verdict: String {
        if let failure { return failure }
        if let listedName { return TuningError.alreadyListed(name: listedName).explanation }
        return "Up to an octave from standard on each string."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                HStack(spacing: Spacing.medium) {
                    Text("New tuning")
                        .screenTitleStyle()
                    Spacer(minLength: 0)
                    Button("Cancel", action: onCancel)
                        .buttonStyle(.sticker(.quiet))
                    Button("Save tuning") { onSave(openMidiNumbers) }
                        .buttonStyle(.sticker)
                        .disabled(listedName != nil)
                }
                HStack(spacing: Spacing.small) {
                    ForEach(instrument.stringsByPitch, id: \.number) { string in
                        StringPitchStepper(
                            string: string.number,
                            noteName: noteName(onString: string.number),
                            offsetFromStandard: openMidiNumbers[string.number - 1] - string.note.midiNumber,
                            canLower: canMove(string: string.number, by: -1),
                            canRaise: canMove(string: string.number, by: 1),
                            onLower: { move(string: string.number, by: -1) },
                            onRaise: { move(string: string.number, by: 1) }
                        )
                    }
                }
                Text(verdict)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, Spacing.medium)
                    .padding(.vertical, Spacing.xSmall)
                    .background(Palette.paper, in: .capsule)
            }
            .padding(.horizontal, Spacing.large)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollRestingOnLaunchGrid()
        .sensoryFeedback(.selection, trigger: openMidiNumbers)
    }

    private func noteName(onString string: Int) -> String {
        Note.from(midiNumber: openMidiNumbers[string - 1])?.displayName(style: notation.style) ?? "—"
    }

    private func canMove(string: Int, by semitones: Int) -> Bool {
        Tunings.allowedMidiNumbers(forString: string, of: instrument).contains(openMidiNumbers[string - 1] + semitones)
    }

    private func move(string: Int, by semitones: Int) {
        guard canMove(string: string, by: semitones) else { return }
        openMidiNumbers[string - 1] += semitones
    }
}

private struct StringPitchStepper: View {
    let string: Int
    let noteName: String
    let offsetFromStandard: Int
    let canLower: Bool
    let canRaise: Bool
    let onLower: () -> Void
    let onRaise: () -> Void

    private var offsetText: String {
        offsetFromStandard == 0 ? "standard" : offsetFromStandard.formatted(.number.sign(strategy: .always()))
    }

    var body: some View {
        VStack(spacing: Spacing.xSmall) {
            Text("String \(string)")
                .eyebrowStyle()
            step(systemImage: "plus", label: "Raise string \(string)", isEnabled: canRaise, action: onRaise)
            Text(noteName)
                .font(Typeface.stat)
                .foregroundStyle(Palette.ink)
                .contentTransition(.numericText())
            Text(offsetText)
                .font(Typeface.caption)
                .foregroundStyle(offsetFromStandard == 0 ? Palette.inkSoft : Palette.accent)
                .monospacedDigit()
            step(systemImage: "minus", label: "Lower string \(string)", isEnabled: canLower, action: onLower)
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .padding(.vertical, Spacing.small)
        .frame(maxWidth: .infinity)
        .paperPanel()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("String \(string)")
        .accessibilityValue(noteName)
    }

    private func step(systemImage: String, label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(Typeface.control)
                .foregroundStyle(isEnabled ? Palette.ink : Palette.inkFaint)
                .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                .background(Palette.inkFaint, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}
