import SwiftUI

struct ToolboxScreen<Controls: View, Content: View>: View {
    let title: String
    @ViewBuilder let controls: Controls
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                Text(title)
                    .screenTitleStyle()
                    .layoutPriority(1)
                Spacer(minLength: 0)
                controls
            }
            content
        }
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, Spacing.small)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct ToolboxMenuChip<Value: Hashable>: View {
    struct Option {
        let value: Value
        let label: String
    }

    let title: String
    let options: [Option]
    @Binding var selection: Value

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options, id: \.value) { Text($0.label).tag($0.value) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            SetupChip(title: title, value: options.first { $0.value == selection }?.label ?? "")
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

struct KeyMenuChip: View {
    @Binding var key: Key

    @EnvironmentObject private var notation: NotationSettings

    private var tonic: Binding<NoteName> {
        Binding(get: { key.tonic }, set: { key = Key(tonic: $0, mode: key.mode) })
    }

    private var mode: Binding<Mode> {
        Binding(get: { key.mode }, set: { key = Key(tonic: key.tonic, mode: $0) })
    }

    var body: some View {
        Menu {
            Picker("Major or minor", selection: mode) {
                ForEach(Mode.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            Picker("Key note", selection: tonic) {
                ForEach(NoteName.allCases, id: \.self) { Text($0.displayName(style: notation.style)).tag($0) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            SetupChip(title: "Key", value: key.title(style: notation.style))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: key)
    }
}

extension Mode {
    var title: String {
        switch self {
        case .major: "Major"
        case .minor: "Minor"
        }
    }
}

extension Key {
    func title(style: NotationStyle) -> String {
        "\(tonic.displayName(style: style)) \(mode.title.lowercased())"
    }
}

extension NoteName {
    static func menuOptions(style: NotationStyle) -> [ToolboxMenuChip<NoteName>.Option] {
        allCases.map { ToolboxMenuChip.Option(value: $0, label: $0.displayName(style: style)) }
    }
}

struct ToolboxCaption: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typeface.body)
            .foregroundStyle(Palette.ink)
            .lineLimit(2)
            .minimumScaleFactor(Typeface.tightFitScale)
            .padding(.horizontal, Spacing.medium)
            .frame(minHeight: Sizing.tapTarget)
            .paperPanel(cornerRadius: Sizing.tapTarget / 2)
    }
}

struct ToolboxProblemLine: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .font(Typeface.caption)
            .foregroundStyle(Palette.accent)
            .lineLimit(2)
    }
}

struct ToolboxIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    private static let disabledOpacity = 0.4

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(Typeface.control)
                .foregroundStyle(Palette.ink)
                .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                .paperPanel(cornerRadius: Sizing.tapTarget / 2)
                .opacity(isEnabled ? 1 : Self.disabledOpacity)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct ChordChip: View {
    enum Emphasis {
        case plain, selected, sounding
    }

    let name: String
    let emphasis: Emphasis

    private static let minimumWidth: CGFloat = 52

    var body: some View {
        Text(name)
            .font(Typeface.control)
            .foregroundStyle(emphasis == .plain ? Palette.ink : Palette.onAccent)
            .lineLimit(1)
            .padding(.horizontal, Spacing.medium)
            .frame(minWidth: Self.minimumWidth, minHeight: Sizing.tapTarget)
            .background(fill, in: .capsule)
            .overlay {
                Capsule().strokeBorder(emphasis == .plain ? Palette.inkFaint : Palette.onAccent, lineWidth: Sizing.panelBorder)
            }
            .cutShadow()
            .contentShape(.capsule)
    }

    private var fill: Color {
        switch emphasis {
        case .plain: Palette.paper
        case .selected: Palette.accent
        case .sounding: Palette.jade
        }
    }
}
