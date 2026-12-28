import SwiftUI

enum PathMapStyle: String, CaseIterable {
    case trail
    case neck

    var title: String {
        switch self {
        case .trail: "Trail"
        case .neck: "Neck"
        }
    }

    var systemImage: String {
        switch self {
        case .trail: "point.topleft.down.curvedto.point.bottomright.up.fill"
        case .neck: "tablecells.fill"
        }
    }
}

struct PathMapFlipControl: View {
    @Binding var style: PathMapStyle

    static let width: CGFloat = 56
    private static let symbolSize: CGFloat = 30

    var body: some View {
        VStack(spacing: Spacing.small) {
            ForEach(PathMapStyle.allCases, id: \.self) { choice in
                Button {
                    style = choice
                } label: {
                    VStack(spacing: Spacing.hairline) {
                        Image(systemName: choice.systemImage)
                            .font(Typeface.caption)
                            .foregroundStyle(choice == style ? Palette.onAccent : Palette.ink)
                            .frame(width: Self.symbolSize, height: Self.symbolSize)
                            .background(choice == style ? Palette.accent : Palette.inkFaint, in: .circle)
                        Text(choice.title)
                            .font(Typeface.eyebrow)
                            .foregroundStyle(choice == style ? Palette.ink : Palette.inkSoft)
                    }
                    .frame(width: Self.width, height: Sizing.tapTarget + Spacing.small)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(choice.title) view")
                .accessibilityAddTraits(choice == style ? .isSelected : [])
            }
        }
        .frame(width: Self.width, height: PathMapLayout.height)
        .paperPanel()
    }
}
