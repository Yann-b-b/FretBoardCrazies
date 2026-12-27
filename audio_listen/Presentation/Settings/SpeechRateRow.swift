import SwiftUI

struct SpeechRateRow: View {
    @AppStorage(GameSettingsKeys.speechRate) private var rate = SpeechRate.normal

    private static let chipsWidth: CGFloat = 300

    var body: some View {
        HStack(spacing: Spacing.medium) {
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text("Speech rate")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text("How fast notes are said")
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
            }
            Spacer(minLength: 0)
            ChoiceChips(
                options: SpeechRate.allCases.map { ChoiceChips.Option(value: $0, title: $0.title) },
                selection: $rate
            )
            .frame(width: Self.chipsWidth)
        }
        .padding(.horizontal, Spacing.small)
    }
}

extension SpeechRate {
    var title: String {
        switch self {
        case .slow: "Slow"
        case .normal: "Normal"
        case .fast: "Fast"
        }
    }
}
