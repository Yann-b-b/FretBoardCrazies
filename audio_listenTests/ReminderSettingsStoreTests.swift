import Foundation
import Testing
@testable import audio_listen

struct ReminderSettingsStoreTests {
    private func emptyDefaults() -> UserDefaults {
        let suiteName = "ReminderSettingsStoreTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func reminderIsOffUntilThePlayerTurnsItOn() {
        let store = ReminderSettingsStore(defaults: emptyDefaults())
        #expect(store.load() == ReminderSettings.off)
        #expect(!store.load().isEnabled)
    }

    @Test func savedSettingsAreReadBack() {
        let defaults = emptyDefaults()
        let chosen = ReminderSettings(isEnabled: true, hour: 7, minute: 45)
        ReminderSettingsStore(defaults: defaults).save(chosen)
        #expect(ReminderSettingsStore(defaults: defaults).load() == chosen)
    }

    @Test func unreadableStoredSettingsFallBackToOff() {
        let defaults = emptyDefaults()
        defaults.set(Data("not json".utf8), forKey: GameSettingsKeys.practiceReminder)
        #expect(ReminderSettingsStore(defaults: defaults).load() == ReminderSettings.off)
    }

    @Test func timeOfDayCarriesTheChosenHourAndMinute() {
        let settings = ReminderSettings(isEnabled: true, hour: 7, minute: 45)
        #expect(settings.timeOfDay == DateComponents(hour: 7, minute: 45))
    }
}
