import SwiftUI

enum DrillMode: String, CaseIterable, Identifiable {
    case notes
    case findThemAll
    case byEar

    var id: String { rawValue }

    var title: String {
        switch self {
        case .notes: "Notes"
        case .findThemAll: "Find all"
        case .byEar: "By ear"
        }
    }

    var screenTitle: String {
        switch self {
        case .notes: "Fretboard Drill"
        case .findThemAll: "Find them all"
        case .byEar: "By ear"
        }
    }
}

struct DrillModeSwitch: View {
    @AppStorage(GameSettingsKeys.drillMode) private var mode = DrillMode.notes

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DrillMode.allCases) { choice in
                Button(choice.title) {
                    mode = choice
                }
                .buttonStyle(.plain)
                .font(Typeface.control)
                .foregroundStyle(choice == mode ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, Spacing.medium)
                .frame(height: Sizing.tapTarget - Spacing.small)
                .background(choice == mode ? Palette.accent : .clear, in: .capsule)
                .contentShape(.capsule)
                .accessibilityAddTraits(choice == mode ? .isSelected : [])
            }
        }
        .padding(Spacing.xSmall)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
        .sensoryFeedback(.selection, trigger: mode)
    }
}
