#if os(iOS)
import XCTest

enum WalkthroughStep {
    case pause(TimeInterval)
    case tap(String, effect: ExpectedEffect)
    case tapWithoutWaiting(String)
    case answerCorrectly(times: Int)
    case swipeUp
}

struct Walkthrough {
    let name: String
    var mode = FrameScenario.Mode.tapping
    let fixture: FrameFixtureConfiguration
    var launchArguments: [String] = []
    var instrument = FrameInstrument.guitar
    let steps: [WalkthroughStep]
}

enum WalkthroughCatalogue {
    private static let glance: TimeInterval = 1.5
    private static let read: TimeInterval = 3
    private static let sessionGoal = 30
    private static let answersBeforeTheGoal = 6
    private static let answersPastTheGoal = 3

    private static func recorded(
        progress: FrameFixtureConfiguration.Progress = .empty,
        collection: FrameFixtureConfiguration.Collection = .none,
        startingSessionCount: Int = 0,
        startingTab: FrameFixtureConfiguration.Tab? = .drill
    ) -> FrameFixtureConfiguration {
        FrameFixtureConfiguration(
            progress: progress,
            collection: collection,
            startingSessionCount: startingSessionCount,
            startingTab: startingTab,
            motion: true,
            showsTouches: true
        )
    }

    static let walkthroughs: [Walkthrough] = [
        Walkthrough(name: "first-launch", fixture: recorded(startingTab: nil), steps: [
            .pause(read),
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .pause(read),
            .tapWithoutWaiting("Stage 2"),
            .pause(read),
            .tapWithoutWaiting("Stage 1"),
            .pause(glance),
            .tap("Start session", effect: .shows("Start")),
            .pause(read),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 3),
            .tap("End", effect: .shows("Continue")),
            .pause(glance)
        ]),
        Walkthrough(
            name: "path-session",
            fixture: recorded(progress: .pathStarted, startingSessionCount: sessionGoal - answersBeforeTheGoal, startingTab: .path),
            steps: [
                .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
                .pause(read),
                .tap("Start session", effect: .shows("Continue")),
                .pause(read),
                .tap("Continue", effect: .shows("End")),
                .answerCorrectly(times: answersBeforeTheGoal),
                .pause(glance),
                .answerCorrectly(times: answersPastTheGoal),
                .tap("End", effect: .shows("Continue")),
                .pause(glance),
                .tap("Back to the Path", effect: .shows("Restart")),
                .pause(read),
                .tap("Continue", effect: .shows("Back to the Path")),
                .tap("Free practice", effect: .hides("Back to the Path")),
                .pause(read)
            ]
        ),
        Walkthrough(name: "quest-gift-wardrobe", fixture: recorded(collection: .giftReady), steps: [
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .pause(glance),
            .tap("Daily quests", effect: .shows("Close quests")),
            .pause(read),
            .tap("Close quests", effect: .hides("Close quests")),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 1),
            .pause(glance),
            .tap("End", effect: .shows("Start")),
            .pause(glance),
            .tap("Collection", effect: .selectsTheButton),
            .pause(glance),
            .tap("Riff", effect: .selectsTheButton),
            .pause(read),
            .tap("Wear Teal feathers", effect: .hides("Wear Teal feathers")),
            .pause(read),
            .swipeUp,
            .pause(read),
            .swipeUp,
            .pause(read)
        ]),
        Walkthrough(name: "trophy-look", fixture: recorded(collection: .trophyReady), steps: [
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .pause(glance),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 1),
            .pause(glance),
            .tap("End", effect: .shows("Start")),
            .tap("Collection", effect: .selectsTheButton),
            .pause(read),
            .swipeUp,
            .pause(read),
            .tap("Looks", effect: .selectsTheButton),
            .pause(read),
            .tapWithoutWaiting("Jade markers"),
            .pause(read),
            .tap("Drill", effect: .selectsTheButton),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 3),
            .tap("End", effect: .shows("Start")),
            .pause(glance)
        ]),
        Walkthrough(name: "coach-paywall", fixture: recorded(progress: .midway, collection: .partEarned), steps: [
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .tap("Progress", effect: .selectsTheButton),
            .pause(read),
            .swipeUp,
            .pause(read),
            .swipeUp,
            .pause(read),
            .tap("Weak spots drill", effect: .shows("Restore purchases")),
            .pause(read),
            .pause(read),
            .tap("Monthly", effect: .hides("Restore purchases")),
            .pause(read),
            .tap("Drill weak spots", effect: .shows("Back to Progress")),
            .pause(read),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 2),
            .tap("End", effect: .shows("Start")),
            .tap("Back to Progress", effect: .hides("Back to Progress")),
            .pause(glance)
        ])
    ]

    static func walkthrough(named name: String) throws -> Walkthrough {
        guard let walkthrough = walkthroughs.first(where: { $0.name == name }) else {
            throw FrameWalkError.unknownScenarios([name])
        }
        return walkthrough
    }
}
#endif
