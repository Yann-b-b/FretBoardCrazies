import SwiftUI

struct ChoiceChips<Value: Hashable>: View {
    struct Option {
        let value: Value
        let title: String
    }

    let options: [Option]
    @Binding var selection: Value

    @Namespace private var selectionIndicator

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection
                Button {
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(Typeface.control)
                        .foregroundStyle(isSelected ? Palette.onAccent : Palette.inkSoft)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: Sizing.tapTarget)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Palette.accent)
                                    .matchedGeometryEffect(id: "selection", in: selectionIndicator)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.xSmall)
        .background(Palette.inkFaint, in: .capsule)
        .animation(Motion.bouncy, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
