import SwiftUI

struct PaperBackdrop: View {
    let assetName: String

    var body: some View {
        Image(decorative: assetName)
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }
}

private struct PaperPanel: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(Palette.paper, in: .rect(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(Palette.inkFaint, lineWidth: Sizing.panelBorder)
            }
            .cutShadow()
    }
}

private struct NavigationGlass<Outline: Shape>: ViewModifier {
    let outline: Outline

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(.regular, in: outline)
        } else {
            content
                .background(.ultraThinMaterial, in: outline)
                .cutShadow()
        }
    }
}

extension View {
    func paperPanel(cornerRadius: CGFloat = Radius.panel) -> some View {
        modifier(PaperPanel(cornerRadius: cornerRadius))
    }

    func navigationGlass(in outline: some Shape) -> some View {
        modifier(NavigationGlass(outline: outline))
    }
}
