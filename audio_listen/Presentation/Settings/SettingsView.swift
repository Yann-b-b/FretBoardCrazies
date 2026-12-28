import SwiftUI

struct SettingsView: View {
    @AppStorage(GameSettingsKeys.countdownEnabled) private var countdownEnabled = false
    @AppStorage(GameSettingsKeys.touchMode) private var touchMode = false
    @AppStorage(GameSettingsKeys.leftHanded) private var leftHanded = false
    @AppStorage(GameSettingsKeys.playNotesOnTap) private var playNotesOnTap = TapSoundStore.playsNotesUntilChosen
    @AppStorage(SelectedInstrumentStore.userDefaultsKey) private var selectedInstrumentId = "guitar"
    @AppStorage(GameSettingsKeys.sessionGoal) private var sessionGoal = SessionGoal.standard
    @AppStorage(GameSettingsKeys.spaceMode) private var spaceStrength = SpaceStrength.standard
    @EnvironmentObject private var notation: NotationSettings
    @EnvironmentObject private var subscription: SubscriptionState
    @Environment(\.activeStyle) private var activeStyle
    @State private var isShowingPaywall = false
    @State private var isShowingAdvanced = false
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
                section("Path session goal") {
                    ChoiceChips(
                        options: SessionGoal.allCases.map { ChoiceChips.Option(value: $0, title: "\($0.correctAnswers) notes") },
                        selection: $sessionGoal
                    )
                    .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
                }
                section("Space mode") {
                    ChoiceChips(
                        options: SpaceStrength.allCases.map { ChoiceChips.Option(value: $0, title: $0.title) },
                        selection: $spaceStrength
                    )
                    .paperPanel(cornerRadius: Radius.panel + Spacing.xSmall)
                }
                section("Game") {
                    VStack(spacing: Spacing.small) {
                        settingToggle("Countdown", detail: "3-2-1 before each prompt", isOn: $countdownEnabled)
                        rowDivider
                        settingToggle("Touch mode", detail: "Tap notes instead of playing", isOn: $touchMode)
                        rowDivider
                        settingToggle("Play notes on tap", detail: "A right tap in touch mode sounds its note", isOn: $playNotesOnTap)
                        rowDivider
                        settingToggle("Left-handed", detail: "Mirror every fretboard, nut on the right", isOn: $leftHanded)
                    }
                    .padding(Spacing.medium)
                    .frame(maxWidth: .infinity)
                    .paperPanel()
                }
                section("Hands-free") {
                    VStack(spacing: Spacing.small) {
                        HandsFreeToggle(layout: .row)
                        rowDivider
                        SpeechRateRow()
                    }
                    .padding(Spacing.medium)
                    .frame(maxWidth: .infinity)
                    .paperPanel()
                }
                section("More") {
                    AdvancedSettingsRow(instrument: SelectedInstrumentStore().selectedInstrument) { isShowingAdvanced = true }
                }
                section("Practice reminder") {
                    ReminderSettingsRow(reminder: AppDependencyContainer.shared.practiceReminder) { isOn in
                        settingToggle("Daily reminder", detail: "One nudge a day, skipped once you have practised", isOn: isOn)
                    }
                    .padding(Spacing.medium)
                    .frame(maxWidth: .infinity)
                    .paperPanel()
                }
                section("Pro") {
                    proRow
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
        .paywall(isPresented: $isShowingPaywall)
        .advancedSettings(isPresented: $isShowingAdvanced)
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

    private static let companionSize: CGFloat = 52

    private var proRow: some View {
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: subscription.isSubscribed ? .cheer : .wink)
                .frame(width: Self.companionSize, height: Self.companionSize)
            VStack(alignment: .leading, spacing: Spacing.hairline) {
                Text(subscription.isSubscribed ? "Pro is active" : "FretBoardMastery Pro")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Text(proDetail)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
            }
            Spacer(minLength: 0)
            if !subscription.isSubscribed {
                Button("See what Pro adds") { isShowingPaywall = true }
                    .buttonStyle(.sticker)
            } else if let cancelSimulatedSubscription = subscription.cancelSimulatedSubscription {
                Button("Debug: cancel simulated Pro", action: cancelSimulatedSubscription)
                    .buttonStyle(.sticker(.destructive))
                    .fixedSize()
            }
        }
        .padding(.horizontal, Spacing.small)
    }

    private var proDetail: String {
        guard subscription.isSubscribed else { return "\(CompanionLook.name)'s coaching drills, insights and Pro looks" }
        return subscription.isSimulated ? "Simulated purchase (debug build)" : "\(CompanionLook.name) is coaching you on the Progress page"
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Palette.inkFaint)
            .frame(height: Sizing.panelBorder)
    }
}
