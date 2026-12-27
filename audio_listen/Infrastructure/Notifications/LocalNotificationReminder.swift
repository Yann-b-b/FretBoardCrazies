import Foundation
import UserNotifications
import os

struct ReminderFireTime: Equatable {
    let components: DateComponents
    let repeats: Bool
}

struct LocalNotificationReminder: PracticeReminderScheduling {
    static let message = "A few minutes on the fretboard?"
    static let daysPlannedAhead = 14

    private static let logger = Logger(subsystem: "audio_listen", category: "LocalNotificationReminder")
    private static let identifiers = (0..<daysPlannedAhead).map { "practice-reminder.\($0)" }

    private let clock: Clock
    private let calendar: Calendar

    init(clock: Clock, calendar: Calendar) {
        self.clock = clock
        self.calendar = calendar
    }

    private var center: UNUserNotificationCenter { .current() }

    static func fireTimes(dailyAt time: DateComponents, skippingToday: Bool, now: Date, calendar: Calendar) -> [ReminderFireTime] {
        let everyDay = [ReminderFireTime(components: DateComponents(hour: time.hour, minute: time.minute), repeats: true)]
        guard skippingToday,
              let hour = time.hour,
              let minute = time.minute,
              let todaysReminder = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now),
              todaysReminder > now
        else { return everyDay }
        return (1...daysPlannedAhead).compactMap { daysAhead in
            guard let day = calendar.date(byAdding: .day, value: daysAhead, to: now) else { return nil }
            let date = calendar.dateComponents([.year, .month, .day], from: day)
            let components = DateComponents(year: date.year, month: date.month, day: date.day, hour: hour, minute: minute)
            return ReminderFireTime(components: components, repeats: false)
        }
    }

    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            Self.logger.error("Notification permission could not be requested: \(error.localizedDescription)")
            return false
        }
    }

    func schedule(dailyAt time: DateComponents, skippingToday: Bool) {
        cancel()
        let fireTimes = Self.fireTimes(dailyAt: time, skippingToday: skippingToday, now: clock.now(), calendar: calendar)
        for (identifier, fireTime) in zip(Self.identifiers, fireTimes) {
            let content = UNMutableNotificationContent()
            content.body = Self.message
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: fireTime.components, repeats: fireTime.repeats)
            center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)) { error in
                guard let error else { return }
                Self.logger.error("Practice reminder could not be scheduled: \(error.localizedDescription)")
            }
        }
    }

    func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: Self.identifiers)
    }
}
