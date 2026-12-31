import Foundation

extension Calendar {
    private static let halfADay: TimeInterval = 12 * 60 * 60

    func localDay(ofStoredDayStart storedDayStart: Date) -> Date {
        startOfDay(for: storedDayStart.addingTimeInterval(Self.halfADay))
    }
}
