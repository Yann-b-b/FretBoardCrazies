import SwiftUI

struct ReminderSettingsRow<ReminderToggle: View>: View {
    private let reminder: PracticeReminder
    private let toggle: (Binding<Bool>) -> ReminderToggle

    @State private var settings: ReminderSettings
    @State private var permissionWasDenied = false
    @Environment(\.clock) private var clock
    @Environment(\.openURL) private var openURL

    init(reminder: PracticeReminder, @ViewBuilder toggle: @escaping (Binding<Bool>) -> ReminderToggle) {
        self.reminder = reminder
        self.toggle = toggle
        _settings = State(initialValue: reminder.settings)
    }

    var body: some View {
        VStack(spacing: Spacing.small) {
            toggle(isEnabled)
            if settings.isEnabled {
                rowDivider
                DatePicker("Remind me at", selection: timeOfDay, displayedComponents: .hourAndMinute)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                    .tint(Palette.accent)
                    .padding(.horizontal, Spacing.small)
            }
            if permissionWasDenied {
                rowDivider
                HStack(spacing: Spacing.medium) {
                    Text("Notifications are turned off for this app. Allow them in Settings, then switch the reminder on.")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button("Open Settings", action: openNotificationSettings)
                        .buttonStyle(.sticker)
                        .fixedSize()
                }
                .padding(.horizontal, Spacing.small)
            }
        }
    }

    private var isEnabled: Binding<Bool> {
        Binding(
            get: { settings.isEnabled },
            set: { wantsReminder in
                if wantsReminder {
                    turnOn()
                } else {
                    var chosen = settings
                    chosen.isEnabled = false
                    choose(chosen)
                }
            }
        )
    }

    private var timeOfDay: Binding<Date> {
        Binding(
            get: {
                let now = clock.now()
                return Calendar.current.date(bySettingHour: settings.hour, minute: settings.minute, second: 0, of: now) ?? now
            },
            set: { chosenTime in
                let time = Calendar.current.dateComponents([.hour, .minute], from: chosenTime)
                guard let hour = time.hour, let minute = time.minute else { return }
                choose(ReminderSettings(isEnabled: settings.isEnabled, hour: hour, minute: minute))
            }
        )
    }

    private func turnOn() {
        Task {
            let turnedOn = await reminder.turnOn()
            permissionWasDenied = !turnedOn
            settings = reminder.settings
        }
    }

    private func choose(_ chosen: ReminderSettings) {
        reminder.update(chosen)
        settings = chosen
    }

    private func openNotificationSettings() {
        #if os(iOS)
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
        #else
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") else { return }
        #endif
        openURL(url)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Palette.inkFaint)
            .frame(height: Sizing.panelBorder)
    }
}
