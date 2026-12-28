import SwiftUI

struct DrillControlRow<Status: View>: View {
    let companionExpression: CompanionExpression
    let onSkip: () -> Void
    let onEnd: () -> Void
    let onNext: () -> Void
    let showsNext: Bool
    @ViewBuilder let status: Status

    @Environment(\.activeStyle) private var activeStyle
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var companionHeight: CGFloat { verticalSizeClass == .compact ? 46 : 72 }

    var body: some View {
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: companionExpression)
                .frame(height: companionHeight)
            status
                .spacePlate()
            Spacer(minLength: 0)
            Button("Skip", action: onSkip)
                .buttonStyle(.sticker(.quiet))
                .keyboardShortcut("s", modifiers: [])
            Button("End", action: onEnd)
                .buttonStyle(.sticker(.destructive))
                .keyboardShortcut(.cancelAction)
            if showsNext {
                Button("Next", action: onNext)
                    .buttonStyle(.sticker)
                    .keyboardShortcut(.space, modifiers: [])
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

struct DrillSuccessStatus: View {
    let reactionTime: TimeInterval
    let announcement: DrillAnnouncement?

    @State private var checkPop = false
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var correctHeight: CGFloat { verticalSizeClass == .compact ? 40 : 64 }

    var body: some View {
        HStack(spacing: Spacing.small) {
            Image(decorative: "correct-sticker")
                .resizable()
                .scaledToFit()
                .frame(height: correctHeight)
                .scaleEffect(checkPop ? 1.0 : 0.5)
                .opacity(checkPop ? 1 : 0)
                .onAppear {
                    checkPop = false
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { checkPop = true }
                }
            Text("Correct!")
                .font(Typeface.stat)
                .foregroundStyle(Palette.jade)
                .fixedSize()
            if let announcement {
                Label(announcement.text, systemImage: announcement.systemImage)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.onAccent)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                    .padding(.horizontal, Spacing.medium)
                    .padding(.vertical, Spacing.xSmall)
                    .background(Palette.jade, in: .rect(cornerRadius: Radius.panel))
                    .transition(.scale.combined(with: .opacity))
            } else {
                Text(String(format: "%.2f s", reactionTime))
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.inkSoft)
                    .monospacedDigit()
            }
        }
    }
}
