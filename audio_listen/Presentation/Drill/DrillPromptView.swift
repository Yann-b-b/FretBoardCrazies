import SwiftUI

struct DrillPromptView: View {
    let prompt: DrillPrompt
    let reveal: Bool
    let upcomingPrompt: DrillPrompt?
    let feedback: DrillAnswerFeedback
    let wrongPosition: FretPosition?
    let instrument: Instrument
    let openStringDrill: OpenStringDrill?
    let namesString: Bool
    let fretboardMinHeight: CGFloat
    let fretboardMaxHeight: CGFloat
    let sparksCombo: Int
    let onTap: ((FretPosition) -> Void)?

    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var metrics: DrillLayoutMetrics { DrillLayoutMetrics(verticalSizeClass: verticalSizeClass) }
    private var compact: Bool { metrics.compact }
    private var promptHeight: CGFloat { metrics.promptHeight }
    private var promptNoteSize: CGFloat { metrics.promptNoteSize }

    private var targetNoteName: String {
        prompt.targetNote.name.displayName(style: notation.style)
    }

    private var targetPosition: FretPosition? {
        instrument.positions(for: prompt.targetNote, maxFretInclusive: instrument.fretCount)
            .first { $0.string == prompt.string }
    }

    var body: some View {
        VStack(spacing: compact ? Spacing.small : Spacing.medium) {
            switch prompt.direction {
            case .findPosition:
                promptRow(findPositionPrompt)
                FretboardView(
                    highlightedString: openStringDrill == nil ? prompt.string : nil,
                    highlightedPosition: reveal ? targetPosition : nil,
                    revealLabel: reveal ? targetNoteName : nil,
                    onTap: reveal ? nil : onTap,
                    wrongPosition: reveal ? nil : wrongPosition,
                    minHeight: fretboardMinHeight,
                    instrument: instrument
                )
                .frame(maxHeight: fretboardMaxHeight)
                .background { ComboSparksBackdrop(combo: sparksCombo) }
            case .nameNote:
                promptRow(Text(reveal ? targetNoteName : "Name this note")
                    .font(reveal ? Typeface.display(promptNoteSize) : Typeface.screenTitle)
                    .foregroundStyle(reveal ? Palette.accent : Palette.ink)
                    .spacePlate())
                FretboardView(
                    highlightedPosition: targetPosition,
                    revealLabel: reveal ? targetNoteName : nil,
                    minHeight: fretboardMinHeight,
                    instrument: instrument
                )
                .frame(maxHeight: fretboardMaxHeight)
                .background { ComboSparksBackdrop(combo: sparksCombo) }
            }
        }
    }

    @ViewBuilder
    private var findPositionPrompt: some View {
        if let openStringDrill {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                if let register = openStringDrill.register(of: prompt.targetNote) {
                    Text(Self.word(for: register))
                        .font(Typeface.screenTitle)
                        .foregroundStyle(Palette.ink)
                }
                Text(targetNoteName)
                    .font(Typeface.display(promptNoteSize))
                    .foregroundStyle(Palette.accent)
            }
            .shadow(color: Palette.paper, radius: Self.haloRadius)
            .shadow(color: Palette.paper, radius: Self.haloRadius)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(Self.findNotePromptIdentifierPrefix)\(prompt.string)")
            .spacePlate()
        } else {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                Text(targetNoteName)
                    .font(Typeface.display(promptNoteSize))
                    .foregroundStyle(Palette.accent)
                if namesString {
                    Text("on string \(prompt.string)")
                        .font(Typeface.screenTitle)
                        .foregroundStyle(Palette.ink)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(Self.findNotePromptIdentifierPrefix)\(prompt.string)")
            .spacePlate()
        }
    }

    private static let findNotePromptIdentifierPrefix = "find-note-prompt-string-"
    private static let haloRadius: CGFloat = 3

    private static func word(for register: OpenStringDrill.Register) -> String {
        switch register {
        case .low: "low"
        case .high: "high"
        }
    }

    private func openStringName(of note: Note, in drill: OpenStringDrill) -> String {
        let name = note.name.displayName(style: notation.style)
        return drill.register(of: note).map { "\(Self.word(for: $0)) \(name)" } ?? name
    }

    private func promptRow(_ prompt: some View) -> some View {
        HStack(spacing: Spacing.xLarge) {
            feedback
                .frame(maxWidth: .infinity, alignment: .leading)
            prompt
                .fixedSize()
                .layoutPriority(1)
                .jigglesAtVeryHighCombos(leaningFirstTowards: .topTrailing)
            upcomingPromptPreview
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(height: promptHeight)
    }

    @ViewBuilder
    private var upcomingPromptPreview: some View {
        if let upcomingPrompt {
            VStack(alignment: .trailing, spacing: Spacing.hairline) {
                Text("Next")
                    .eyebrowStyle()
                Text(summary(ofUpcoming: upcomingPrompt))
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.inkSoft)
            }
            .spacePlate()
            .padding(.trailing, Spacing.small)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("upcoming-prompt")
            .jigglesAtVeryHighCombos(leaningFirstTowards: .bottomLeading)
        } else {
            Color.clear
        }
    }

    private func summary(ofUpcoming upcoming: DrillPrompt) -> String {
        switch upcoming.direction {
        case .findPosition:
            if let openStringDrill {
                openStringName(of: upcoming.targetNote, in: openStringDrill)
            } else if namesString {
                "\(upcoming.targetNote.name.displayName(style: notation.style)) · string \(upcoming.string)"
            } else {
                upcoming.targetNote.name.displayName(style: notation.style)
            }
        case .nameNote: "Name a note"
        }
    }
}
