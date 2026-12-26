import SwiftUI

struct InstrumentPicker: View {
    @Binding var selectedId: String

    @Namespace private var selectionIndicator

    private static let spriteSize: CGFloat = 40
    private static let cornerRadius: CGFloat = 18

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            ForEach(Instruments.all, id: \.id) { instrument in
                let isSelected = instrument.id == selectedId
                Button {
                    selectedId = instrument.id
                } label: {
                    VStack(spacing: 0) {
                        Image(decorative: "instrument-\(instrument.id)")
                            .resizable()
                            .scaledToFit()
                            .frame(width: Self.spriteSize, height: Self.spriteSize)
                        Text(instrument.name)
                            .font(Typeface.control)
                            .foregroundStyle(isSelected ? Palette.onAccent : Palette.inkSoft)
                            .lineLimit(1)
                            .minimumScaleFactor(Typeface.tightFitScale)
                    }
                    .padding(.vertical, Spacing.xSmall)
                    .frame(maxWidth: .infinity)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: Self.cornerRadius)
                                .fill(Palette.accent)
                                .matchedGeometryEffect(id: "selection", in: selectionIndicator)
                        }
                    }
                    .contentShape(.rect(cornerRadius: Self.cornerRadius))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(instrument.name)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.xSmall)
        .background(Palette.inkFaint, in: .rect(cornerRadius: Self.cornerRadius + Spacing.xSmall))
        .animation(Motion.bouncy, value: selectedId)
        .sensoryFeedback(.selection, trigger: selectedId)
    }
}
