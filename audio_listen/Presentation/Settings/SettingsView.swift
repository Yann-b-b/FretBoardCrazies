import SwiftUI

struct SettingsView: View {
    @AppStorage(GameSettingsKeys.countdownEnabled) private var countdownEnabled = false
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @EnvironmentObject private var notation: NotationSettings
    @State private var fretRange = FretRangeStore().load()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                Text("Settings")
                    .screenTitleStyle()
                section("Instrument") {
                    InstrumentPicker(selectedId: $selectedInstrumentId)
                        .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
                }
                section("Note names") {
                    ChoiceChips(
                        options: [
                            ChoiceChips.Option(value: NotationStyle.letters, title: "C D E"),
                            ChoiceChips.Option(value: NotationStyle.solfege, title: "do ré mi")
                        ],
                        selection: $notation.style
                    )
                    .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
                }
                section("Frets to drill") {
                    ChoiceChips(
                        options: FretRange.allCases.map { ChoiceChips.Option(value: $0, title: $0.title) },
                        selection: $fretRange
                    )
                    .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
                }
                section("Game") {
                    VStack(spacing: Spacing.small) {
                        settingToggle("Countdown", detail: "3-2-1 before each prompt", isOn: $countdownEnabled)
                        rowDivider
                        settingToggle("Touch mode", detail: "Tap notes instead of playing", isOn: $touchMode)
                    }
                    .padding(Spacing.medium)
                    .frame(maxWidth: .infinity)
                    .paperPanel()
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-settings") }
        .navigationTitle("Settings")
        .onChange(of: fretRange) { _, chosenRange in
            FretRangeStore().save(chosenRange)
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(title)
                .eyebrowStyle()
                .padding(.leading, Spacing.large)
            content()
        }
    }

    private func settingToggle(_ title: String, detail: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text(title)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text(detail)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
            }
        }
        .tint(Palette.accent)
        .padding(.horizontal, Spacing.small)
        .sensoryFeedback(.selection, trigger: isOn.wrappedValue)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Palette.inkFaint)
            .frame(height: Sizing.panelBorder)
    }
}
