import SwiftUI

struct HandsFreeToggle: View {
    enum Layout {
        case compact
        case row
    }

    static let title = "Hands-free"
    static let explanation = "The app says each note, then listens for it"
    static let needsMicrophoneNotice = "Hands-free needs the microphone. Turn off Touch mode to use it."
    private static let unavailableOpacity = 0.5

    let layout: Layout

    @AppStorage(GameSettingsKeys.handsFree) private var isEnabled = false
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false

    private var isOn: Binding<Bool> {
        Binding(
            get: { isEnabled && !touchMode },
            set: { isEnabled = $0 }
        )
    }

    var body: some View {
        Group {
            switch layout {
            case .compact: compactButton
            case .row: switchRow
            }
        }
        .disabled(touchMode)
        .sensoryFeedback(.selection, trigger: isOn.wrappedValue)
    }

    private var compactButton: some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Image(systemName: isOn.wrappedValue ? "ear.fill" : "ear")
                .font(Typeface.sectionTitle)
                .foregroundStyle(isOn.wrappedValue ? Palette.onAccent : Palette.accent)
                .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                .background {
                    if isOn.wrappedValue {
                        Circle().fill(Palette.accent)
                    }
                }
                .paperPanel(cornerRadius: Sizing.tapTarget / 2)
                .opacity(touchMode ? Self.unavailableOpacity : 1)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Self.title)
        .accessibilityHint(touchMode ? Self.needsMicrophoneNotice : Self.explanation)
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private var switchRow: some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text(Self.title)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text(touchMode ? Self.needsMicrophoneNotice : Self.explanation)
                    .font(Typeface.caption)
                    .foregroundStyle(touchMode ? Palette.accent : Palette.inkSoft)
            }
        }
        .tint(Palette.accent)
        .padding(.horizontal, Spacing.small)
    }
}
