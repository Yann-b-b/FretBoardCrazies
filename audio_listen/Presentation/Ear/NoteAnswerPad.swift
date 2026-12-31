import SwiftUI

struct NoteAnswerPad: View {
    let choices: [NoteName]
    let wrongAnswers: Set<NoteName>
    let rightAnswer: NoteName?
    let isHearingSpokenAnswers: Bool
    let onChoose: (NoteName) -> Void
    let onToggleSpokenAnswers: (() -> Void)?

    @EnvironmentObject private var notation: NotationSettings

    static let answerIdentifierPrefix = "note-answer-"
    static let spokenAnswersTitle = "Say it"
    static let keyHeight = Sizing.tapTarget
    private static let keyCornerRadius: CGFloat = 12

    private var isAnswered: Bool { rightAnswer != nil }

    var body: some View {
        HStack(spacing: Spacing.small) {
            ForEach(choices, id: \.self) { name in
                Button {
                    onChoose(name)
                } label: {
                    Text(name.displayName(style: notation.style))
                        .font(Typeface.control)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(ink(for: name))
                        .frame(maxWidth: .infinity)
                        .frame(height: Self.keyHeight)
                        .background(fill(for: name), in: .rect(cornerRadius: Self.keyCornerRadius))
                        .paperPanel(cornerRadius: Self.keyCornerRadius)
                }
                .buttonStyle(.plain)
                .disabled(isAnswered && name != rightAnswer && !wrongAnswers.contains(name))
                .allowsHitTesting(!isAnswered && !wrongAnswers.contains(name))
                .accessibilityIdentifier("\(Self.answerIdentifierPrefix)\(name.rawValue)")
            }
            if let onToggleSpokenAnswers {
                Button(action: onToggleSpokenAnswers) {
                    Label(Self.spokenAnswersTitle, systemImage: isHearingSpokenAnswers ? "mic.fill" : "mic.slash")
                        .font(Typeface.control)
                        .foregroundStyle(isHearingSpokenAnswers ? Palette.onAccent : Palette.ink)
                        .padding(.horizontal, Spacing.medium)
                        .frame(height: Self.keyHeight)
                        .background(isHearingSpokenAnswers ? Palette.accent : .clear, in: .capsule)
                        .paperPanel(cornerRadius: Self.keyHeight / 2)
                }
                .buttonStyle(.plain)
                .fixedSize()
                .disabled(isAnswered)
                .accessibilityAddTraits(isHearingSpokenAnswers ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: isHearingSpokenAnswers)
    }

    private func fill(for name: NoteName) -> Color {
        if name == rightAnswer { return Palette.accent }
        return wrongAnswers.contains(name) ? Palette.miss : .clear
    }

    private func ink(for name: NoteName) -> Color {
        name == rightAnswer || wrongAnswers.contains(name) ? Palette.onAccent : Palette.ink
    }
}
