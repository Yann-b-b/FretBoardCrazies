import Foundation
import os

struct ReminderSettings: Codable, Equatable {
    var isEnabled: Bool
    var hour: Int
    var minute: Int

    static let off = ReminderSettings(isEnabled: false, hour: 19, minute: 0)

    var timeOfDay: DateComponents {
        DateComponents(hour: hour, minute: minute)
    }
}

struct ReminderSettingsStore {
    private static let logger = Logger(subsystem: "audio_listen", category: "ReminderSettingsStore")

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> ReminderSettings {
        guard let data = defaults.data(forKey: GameSettingsKeys.practiceReminder) else { return .off }
        do {
            return try JSONDecoder().decode(ReminderSettings.self, from: data)
        } catch {
            Self.logger.error("Stored reminder settings could not be read: \(error.localizedDescription)")
            return .off
        }
    }

    func save(_ settings: ReminderSettings) {
        do {
            defaults.set(try JSONEncoder().encode(settings), forKey: GameSettingsKeys.practiceReminder)
        } catch {
            Self.logger.error("Reminder settings could not be saved: \(error.localizedDescription)")
        }
    }
}
