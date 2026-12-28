import SwiftUI

struct DrillControlRow<Status: View>: View {
    let onSkip: () -> Void
    let onEnd: () -> Void
    let onNext: () -> Void
    let showsNext: Bool
    @ViewBuilder let status: Status

    var body: some View {
        HStack(spacing: Spacing.medium) {
            status
                .spacePlate()
                .padding(.leading, Spacing.medium)
                .jigglesAtVeryHighCombos(leaningFirstTowards: .topLeading)
            Spacer(minLength: 0)
            Button("Skip", action: onSkip)
                .buttonStyle(.sticker(.quiet))
                .keyboardShortcut("s", modifiers: [])
                .jigglesAtVeryHighCombos(leaningFirstTowards: .bottomTrailing)
            Button("End", action: onEnd)
                .buttonStyle(.sticker(.destructive))
                .keyboardShortcut(.cancelAction)
                .jigglesAtVeryHighCombos(leaningFirstTowards: .topLeading)
            if showsNext {
                Button("Next", action: onNext)
                    .buttonStyle(.sticker)
                    .keyboardShortcut(.space, modifiers: [])
                    .jigglesAtVeryHighCombos(leaningFirstTowards: .topTrailing)
            }
        }
        .frame(minHeight: Sizing.controlHeight + Sizing.cutDepth)
    }
}

struct DrillCountdownStatus: View {
    let remaining: Int

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var countdownSize: CGFloat { verticalSizeClass == .compact ? 36 : 56 }

    var body: some View {
        Text("\(remaining)")
            .font(Typeface.display(countdownSize))
            .foregroundStyle(Palette.accent)
            .contentTransition(.numericText(countsDown: true))
            .animation(Motion.bouncy, value: remaining)
    }
}

enum HandsFreePhase {
    case speaking
    case listening
}

struct DrillListeningStatus: View {
    let touchMode: Bool
    let detectedNote: Note?
    var handsFreePhase: HandsFreePhase?

    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled

    var body: some View {
        HStack(spacing: Spacing.small) {
            if touchMode {
                Label("Tap the note on the fretboard", systemImage: "hand.tap.fill")
                    .font(Typeface.body)
                    .foregroundStyle(Palette.inkSoft)
            } else if handsFreePhase == .speaking {
                Label("Saying the note", systemImage: "speaker.wave.2.fill")
                    .font(Typeface.body)
                    .foregroundStyle(Palette.inkSoft)
            } else {
                Image(systemName: handsFreePhase == nil ? "waveform" : "ear.fill")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.accent)
                    .symbolEffect(.variableColor.iterative, isActive: ambientMotionEnabled)
                Text(handsFreePhase == nil ? "Detected" : "Hands-free · heard")
                    .eyebrowStyle()
                Text(detectedNote?.displayName(style: notation.style) ?? "—")
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
            }
        }
    }
}
