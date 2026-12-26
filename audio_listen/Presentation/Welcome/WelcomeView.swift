import SwiftUI

struct WelcomeView: View {
    let onStart: (InputMode) -> Void

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var chosenMode: InputMode?
    @Environment(\.activeStyle) private var activeStyle

    private static let entryColumnMaxWidth: CGFloat = 340
    private static let wordmarkTilt = Angle.degrees(-2)

    private var compact: Bool { verticalSizeClass == .compact }

    private var wordmark: AttributedString {
        var board = AttributedString("FretBoard")
        board.foregroundColor = Palette.ink
        var mastery = AttributedString("Mastery")
        mastery.foregroundColor = Palette.accent
        return board + mastery
    }

    var body: some View {
        ZStack {
            PaperBackdrop(assetName: "bg-welcome")

            FloatingBeltsView()

            VStack(spacing: compact ? Spacing.medium : Spacing.xLarge) {
                VStack(spacing: Spacing.xSmall) {
                    Text(wordmark)
                        .font(compact ? Typeface.wordmarkCompact : Typeface.wordmarkRegular)
                        .rotationEffect(Self.wordmarkTilt)
                        .minimumScaleFactor(Typeface.tightFitScale)
                        .lineLimit(1)
                        .accessibilityAddTraits(.isHeader)
                    Text("Learn every note on the fretboard, one drill at a time.")
                        .font(compact ? Typeface.body : Typeface.sectionTitle)
                        .foregroundStyle(Palette.inkSoft)
                        .multilineTextAlignment(.center)
                }
                HStack(spacing: Spacing.large) {
                    CompanionView(look: activeStyle.companion, expression: .cheer)
                        .frame(height: compact ? 96 : 140)
                    VStack(spacing: Spacing.medium) {
                        ForEach(InputMode.allCases, id: \.self, content: entryButton)
                    }
                    .frame(maxWidth: Self.entryColumnMaxWidth)
                    Image(decorative: "flame-large")
                        .resizable()
                        .scaledToFit()
                        .frame(height: compact ? 44 : 60)
                }
            }
            .padding(compact ? Spacing.large : Spacing.xxLarge)
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: chosenMode)
    }

    private func entryButton(for mode: InputMode) -> some View {
        Button {
            chosenMode = mode
            onStart(mode)
        } label: {
            Label(mode.title, systemImage: mode.systemImage)
        }
        .buttonStyle(.sticker(mode == .instrument ? .primary : .quiet, fillsWidth: true))
        .accessibilityLabel(mode.title)
    }
}

#Preview {
    WelcomeView(onStart: { _ in })
}
