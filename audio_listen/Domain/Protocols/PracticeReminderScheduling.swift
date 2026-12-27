import Foundation

protocol PracticeReminderScheduling {
    func requestPermission() async -> Bool
    func schedule(dailyAt time: DateComponents, skippingToday: Bool)
    func cancel()
}
