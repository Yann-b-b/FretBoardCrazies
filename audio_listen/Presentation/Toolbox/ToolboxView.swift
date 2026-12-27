import SwiftUI

struct ToolboxView: View {
    @Binding var openTool: ToolboxTool?

    private static let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.medium), count: 2)
    private static let iconSize: CGFloat = 48
    private static let cardHeight: CGFloat = 128

    var body: some View {
        if let openTool {
            ToolboxToolView(tool: openTool)
                .environment(\.leaveToolboxTool) { self.openTool = nil }
        } else {
            toolList
        }
    }

    private var toolList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.small) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
                    Text("Toolbox")
                        .screenTitleStyle()
                    Text("Four tools for chords and scales. All of them are free to open.")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(Typeface.tightFitScale)
                }
                .frame(minHeight: Sizing.tapTarget)
                LazyVGrid(columns: Self.columns, spacing: Spacing.medium) {
                    ForEach(ToolboxTool.allCases) { tool in
                        toolCard(tool)
                    }
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-drill") }
    }

    private func toolCard(_ tool: ToolboxTool) -> some View {
        Button {
            openTool = tool
        } label: {
            HStack(spacing: Spacing.medium) {
                Image(systemName: tool.systemImage)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: Self.iconSize, height: Self.iconSize)
                    .background(Palette.accent, in: .circle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    Text(tool.title)
                        .font(Typeface.stat)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Typeface.tightFitScale)
                    Text(tool.summary)
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Typeface.control)
                    .foregroundStyle(Palette.accent)
                    .accessibilityHidden(true)
            }
            .padding(Spacing.large)
            .frame(maxWidth: .infinity, minHeight: Self.cardHeight, alignment: .leading)
            .paperPanel()
            .contentShape(.rect(cornerRadius: Radius.panel))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tool.title)
        .accessibilityHint(tool.summary)
        .accessibilityAddTraits(.isButton)
    }
}

extension ToolboxTool {
    var summary: String {
        switch self {
        case .chordChart: "Pick a root and a chord type, see its shapes on the neck and hear it."
        case .scaleExplorer: "Pick a root and a scale, see every note of it across the neck or one position at a time."
        case .progression: "Build a chord progression in a key, or have one suggested, and play it back."
        case .backingTrack: "Loop a progression at your tempo and play along with its scale on the neck."
        }
    }
}

private struct LeaveToolboxToolKey: EnvironmentKey {
    static let defaultValue: (() -> Void)? = nil
}

extension EnvironmentValues {
    var leaveToolboxTool: (() -> Void)? {
        get { self[LeaveToolboxToolKey.self] }
        set { self[LeaveToolboxToolKey.self] = newValue }
    }
}
