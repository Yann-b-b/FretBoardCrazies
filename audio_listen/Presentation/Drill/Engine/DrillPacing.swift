import Foundation

struct DrillPacing: Equatable {
    static let sessionHoldAfterCorrectSeconds: TimeInterval = 1.0

    let countsDownBeforeFirstPrompt: Bool
    let holdAfterCorrectSeconds: TimeInterval
    let holdForAnnouncementSeconds: TimeInterval

    static let sprint = DrillPacing(countsDownBeforeFirstPrompt: false, holdAfterCorrectSeconds: 0, holdForAnnouncementSeconds: 0)

    static func session(countdownEnabled: Bool) -> DrillPacing {
        DrillPacing(
            countsDownBeforeFirstPrompt: countdownEnabled,
            holdAfterCorrectSeconds: sessionHoldAfterCorrectSeconds,
            holdForAnnouncementSeconds: DrillTuning.announcementHoldSeconds
        )
    }

    func holdSeconds(showingAnnouncement: Bool) -> TimeInterval {
        showingAnnouncement ? holdForAnnouncementSeconds : holdAfterCorrectSeconds
    }
}
