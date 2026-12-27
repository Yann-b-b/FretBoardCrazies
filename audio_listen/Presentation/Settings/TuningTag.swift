import SwiftUI

struct TuningTag: View {
    let name: String
    var showsName = true

    var body: some View {
        mark
            .font(Typeface.caption)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.xSmall)
            .paperPanel(cornerRadius: Spacing.large)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Tuning")
            .accessibilityValue(name)
    }

    @ViewBuilder
    private var mark: some View {
        if showsName {
            Label(name, systemImage: "tuningfork")
        } else {
            Image(systemName: "tuningfork")
        }
    }
}

struct OpenStringTargets: View {
    let instrument: Instrument
    let targetString: Int?

    @EnvironmentObject private var notation: NotationSettings

    var body: some View {
        HStack(spacing: Spacing.small) {
            if let tuningName = instrument.tuningName {
                TuningTag(name: tuningName)
            }
            HStack(spacing: Spacing.xSmall) {
                ForEach(instrument.stringsByPitch, id: \.number) { string in
                    let isTarget = string.number == targetString
                    Text(string.note.displayName(style: notation.style))
                        .font(Typeface.control)
                        .foregroundStyle(isTarget ? Palette.onAccent : Palette.inkSoft)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, Spacing.small)
                        .frame(minWidth: Sizing.tapTarget, minHeight: Sizing.tapTarget - Spacing.small)
                        .background(isTarget ? Palette.accent : Color.clear, in: .capsule)
                        .accessibilityLabel("String \(string.number), \(string.note.displayName(style: notation.style))")
                        .accessibilityAddTraits(isTarget ? .isSelected : [])
                }
            }
            .padding(Spacing.xSmall)
            .background(Palette.paper, in: .capsule)
            .overlay { Capsule().strokeBorder(Palette.inkFaint, lineWidth: Sizing.panelBorder) }
            .animation(Motion.settle, value: targetString)
        }
    }
}
