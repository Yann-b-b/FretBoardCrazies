import SwiftUI

struct CompanionView: View {
    let look: CompanionLook
    var expression = CompanionExpression.idle

    private static let shadowRadius: CGFloat = 1.5
    private static let shadowDrop: CGFloat = 1.5

    var body: some View {
        ZStack {
            ForEach(look.edgeAssets, id: \.self, content: layer)
            layer(look.bodyAsset)
            layer(expression.assetName)
            ForEach(look.accessoryAssets, id: \.self, content: layer)
        }
        .aspectRatio(1, contentMode: .fit)
        .compositingGroup()
        .shadow(color: Palette.stickerShadow, radius: Self.shadowRadius, y: Self.shadowDrop)
        .accessibilityHidden(true)
    }

    private func layer(_ assetName: String) -> some View {
        Image(decorative: assetName)
            .resizable()
            .scaledToFit()
    }
}

struct SpeechBubble: View {
    let text: String

    private static let tailSize: CGFloat = 10

    var body: some View {
        Text(text)
            .font(Typeface.body)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperPanel(cornerRadius: Spacing.large)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(Palette.paper)
                    .frame(width: Self.tailSize, height: Self.tailSize)
                    .rotationEffect(.degrees(45))
                    .offset(x: -Self.tailSize / 2 + Sizing.panelBorder)
            }
    }
}
