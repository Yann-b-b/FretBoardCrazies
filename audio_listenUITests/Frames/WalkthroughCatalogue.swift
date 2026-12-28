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
    private static let answersBeforeTheGoal = 4
    private static let answersPastTheGoal = 2
    private static let answersThatFinishTheFirstStage = 4
    private static let oneAnswerShortOfTheFirstStar = 4
    private static let sprintOneAnswerFromItsFirstStar = FrameFixtureConfiguration.Sprint(
        secondsLeft: 50,
        correctCount: oneAnswerShortOfTheFirstStar,
        best: 0
    )
    private static let answersInTheRecordedSprint = 4
    private static let comboTwoShortOfAFullSpeedBar = 10
    private static let answersThatFillTheSpeedBar = 8
    private static let fastAnswersForAPartFilledBar = 4
    private static let comboFourShortOfTheFourthSpaceStep = 96
    private static let comboFourShortOfTheLastSpaceStep = 1996
    private static let fastAnswersForARainbowBar = 8
    private static let answersAcrossASpaceStep = 5
    private static let clockRateThatCountsAutomatedTapsAsQuickAnswers = 0.3
    private static let stagesBeforeTheFirstBoss = [1, 2, 3, 4]
    private static let regionStage = "Stage 7"
    private static let octaveStage = "Stage 13"
    private static let bossStage = "Stage 5"
    private static let finalBossStage = "Stage 24"
    private static let silence = FrameFixtureConfiguration.ScriptedPitch(midiNumber: -1, centsOffset: 0, amplitude: 0)
    private static let playedA2 = FrameFixtureConfiguration.ScriptedPitch(midiNumber: 45, centsOffset: 0, amplitude: 0.2)
    private static let oneA2EveryTwoAndAHalfSeconds = Array(repeating: silence, count: 9) + [playedA2]
    private static let secondsForThreeHeardAnswers: TimeInterval = 9

    private static func recorded(
        progress: FrameFixtureConfiguration.Progress = .empty,
        collection: FrameFixtureConfiguration.Collection = .none,
        startingCombo: Int = 0,
        startingComboOfLaterRuns: Int? = nil,
        clockRate: Double? = nil,
        startingFastAnswers: Int = 0,
        startingSessionCount: Int = 0,
        startingTab: FrameFixtureConfiguration.Tab? = .drill,
        pitches: [FrameFixtureConfiguration.ScriptedPitch] = [],
        habit: FrameFixtureConfiguration.Habit? = nil,
        path: FrameFixtureConfiguration.PathOptions? = nil,
        sprint: FrameFixtureConfiguration.Sprint? = nil
    ) -> FrameFixtureConfiguration {
        FrameFixtureConfiguration(
            progress: progress,
            collection: collection,
            startingCombo: startingCombo,
            startingComboOfLaterRuns: startingComboOfLaterRuns,
            clockRate: clockRate,
            startingFastAnswers: startingFastAnswers,
            startingSessionCount: startingSessionCount,
            startingTab: startingTab,
            motion: true,
            showsTouches: true,
            pitches: pitches,
            habit: habit,
            sprint: sprint,
            path: path
        )
    }

    private static let intoSpaceTwice = recorded(
        startingCombo: comboFourShortOfTheFourthSpaceStep,
        startingComboOfLaterRuns: comboFourShortOfTheLastSpaceStep,
        clockRate: clockRateThatCountsAutomatedTapsAsQuickAnswers,
        startingFastAnswers: fastAnswersForARainbowBar
    )
    private static let acrossAnEarlyStepThenTheLast: [WalkthroughStep] = [
        .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
        .tap("Start", effect: .shows("End")),
        .answerCorrectly(times: answersAcrossASpaceStep),
        .pause(glance),
        .tap("End", effect: .shows("Start")),
        .tap("Start", effect: .shows("End")),
        .answerCorrectly(times: answersAcrossASpaceStep),
        .pause(glance),
        .tap("End", effect: .shows("Start")),
        .pause(glance)
    ]

    static let walkthroughs: [Walkthrough] = [
        Walkthrough(
            name: "first-unlock",
            fixture: recorded(
                progress: .pathFirstStageNearlyLearned,
                startingTab: nil,
                path: FrameFixtureConfiguration.PathOptions(unseenLessons: true)
            ),
            steps: [
                .pause(glance),
                .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
                .pause(read),
                .tap("Got it", effect: .shows("Why it matters")),
                .pause(read),
                .tap("Start session", effect: .shows("Start")),
                .pause(glance),
                .tap("Start", effect: .shows("End")),
                .answerCorrectly(times: answersThatFinishTheFirstStage),
                .tap("End", effect: .shows("Continue")),
                .tap("Back to the Path", effect: .shows("Got it")),
                .pause(read),
                .tap("Got it", effect: .shows("Why it matters")),
                .pause(read),
                .tapWithoutWaiting("Stage 1"),
                .pause(read)
            ]
        ),
        Walkthrough(
            name: "path-flip",
            fixture: recorded(progress: .pathPastFirstBoss, startingTab: .path),
            steps: [
                .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
                .pause(read),
                .tap("Neck view", effect: .selectsTheButton),
                .pause(read),
                .tapWithoutWaiting(regionStage),
                .pause(read),
                .tapWithoutWaiting(octaveStage),
                .pause(read),
                .tap("Why it matters", effect: .shows("Got it")),
                .pause(read),
                .tap("Got it", effect: .shows("Why it matters")),
                .tapWithoutWaiting(bossStage),
                .pause(read),
                .tapWithoutWaiting(finalBossStage),
                .pause(read),
                .tap("Trail view", effect: .selectsTheButton),
                .pause(read)
            ]
        ),
        Walkthrough(
            name: "sprint-speed-bar",
            fixture: recorded(
                progress: .pathStarted,
                startingCombo: comboTwoShortOfAFullSpeedBar,
                clockRate: clockRateThatCountsAutomatedTapsAsQuickAnswers,
                startingFastAnswers: fastAnswersForAPartFilledBar,
                startingTab: .path,
                habit: FrameFixtureConfiguration.Habit(streakDays: 3),
                path: FrameFixtureConfiguration.PathOptions(sprintBestsFromStageOne: [15, 12]),
                sprint: sprintOneAnswerFromItsFirstStar
            ),
            steps: [
                .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
                .pause(read),
                .tap("Sprint", effect: .shows("Continue")),
                .pause(glance),
                .tapWithoutWaiting("Continue"),
                .answerCorrectly(times: answersThatFillTheSpeedBar),
                .pause(glance),
                .tap("End", effect: .shows("Again")),
                .pause(read),
                .tap("Back to the Path", effect: .shows("Start session")),
                .pause(read)
            ]
        ),
        Walkthrough(
            name: "boss",
            fixture: recorded(
                startingTab: .path,
                path: FrameFixtureConfiguration.PathOptions(unseenLessons: true, testedOutStageNumbers: stagesBeforeTheFirstBoss),
                sprint: sprintOneAnswerFromItsFirstStar
            ),
            steps: [
                .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
                .pause(read),
                .tap("Got it", effect: .shows("Why it matters")),
                .pause(read),
                .tap("Sprint", effect: .shows("Continue")),
                .pause(read),
                .tap("Continue", effect: .shows("End")),
                .answerCorrectly(times: answersInTheRecordedSprint),
                .tap("End", effect: .shows("Again")),
                .pause(read),
                .tap("Back to the Path", effect: .shows("Start session")),
                .pause(glance),
                .tapWithoutWaiting(bossStage),
                .pause(read)
            ]
        ),
        Walkthrough(
            name: "hands-free",
            mode: .instrument,
            fixture: recorded(pitches: oneA2EveryTwoAndAHalfSeconds),
            steps: [
                .pause(glance),
                .tap(FrameScenario.Mode.instrument.rawValue, effect: .hides(FrameScenario.Mode.instrument.rawValue)),
                .pause(glance),
                .tap("Strings", effect: .shows("Several strings")),
                .tap("Several strings", effect: .shows("E · A")),
                .tap("E · A", effect: .hides("Several strings")),
                .tap("Note", effect: .shows("All notes")),
                .tap("A", effect: .hides("All notes")),
                .pause(glance),
                .tap("Hands-free", effect: .selectsTheButton),
                .pause(read),
                .tap("Start", effect: .shows("End")),
                .pause(secondsForThreeHeardAnswers),
                .tap("End", effect: .shows("Start")),
                .pause(glance),
                .tapWithoutWaiting("Hands-free"),
                .pause(glance)
            ]
        ),
        Walkthrough(name: "explorers", fixture: recorded(startingTab: .path), steps: [
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .tap("Toolbox", effect: .selectsTheButton),
            .pause(read),
            .tap("Chord chart", effect: .shows("Back to the Toolbox")),
            .pause(glance),
            .tap("Type", effect: .shows("Minor 7")),
            .tap("Minor 7", effect: .hides("Minor 7")),
            .tapWithoutWaiting("Hear it"),
            .pause(read),
            .tap("Back to the Toolbox", effect: .shows("Scale explorer")),
            .pause(glance),
            .tap("Scale explorer", effect: .shows("Back to the Toolbox")),
            .pause(glance),
            .tap("Scale", effect: .shows("Minor pentatonic")),
            .tap("Minor pentatonic", effect: .hides("Blues")),
            .pause(glance),
            .tap("One position", effect: .selectsTheButton),
            .pause(glance),
            .tapWithoutWaiting("Next position"),
            .pause(glance),
            .tap("Back to the Toolbox", effect: .shows("Backing track")),
            .pause(glance)
        ]),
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
                .pause(glance),
                .tap("Continue", effect: .shows("End")),
                .answerCorrectly(times: answersBeforeTheGoal),
                .answerCorrectly(times: answersPastTheGoal),
                .tap("End", effect: .shows("Continue")),
                .tap("Back to the Path", effect: .shows("Restart")),
                .pause(read),
                .tap("Continue", effect: .shows("Back to the Path")),
                .tap("Free practice", effect: .hides("Back to the Path")),
                .pause(glance)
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
            .pause(glance),
            .swipeUp,
            .pause(glance)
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
            .pause(glance),
            .tap("Looks", effect: .selectsTheButton),
            .pause(read),
            .tapWithoutWaiting("Jade markers"),
            .pause(read),
            .tap("Drill", effect: .selectsTheButton),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 2),
            .tap("End", effect: .shows("Start")),
            .pause(glance)
        ]),
        Walkthrough(name: "coach-paywall", fixture: recorded(progress: .midway, collection: .partEarned), steps: [
            .tap(FrameScenario.Mode.tapping.rawValue, effect: .hides(FrameScenario.Mode.tapping.rawValue)),
            .tap("Progress", effect: .selectsTheButton),
            .pause(glance),
            .swipeUp,
            .pause(read),
            .swipeUp,
            .pause(glance),
            .tap("Weak spots drill", effect: .shows("Restore purchases")),
            .pause(read),
            .pause(glance),
            .tap("Monthly", effect: .hides("Restore purchases")),
            .pause(read),
            .tap("Drill weak spots", effect: .shows("Back to Progress")),
            .pause(read),
            .tap("Start", effect: .shows("End")),
            .answerCorrectly(times: 2),
            .tap("End", effect: .shows("Start")),
            .tap("Back to Progress", effect: .hides("Back to Progress")),
            .pause(glance)
        ]),
        Walkthrough(name: "space-quiet", fixture: intoSpaceTwice, launchArguments: ["-spaceMode", "quiet"], steps: acrossAnEarlyStepThenTheLast),
        Walkthrough(name: "space-medium", fixture: intoSpaceTwice, launchArguments: ["-spaceMode", "medium"], steps: acrossAnEarlyStepThenTheLast),
        Walkthrough(name: "space-full", fixture: intoSpaceTwice, launchArguments: ["-spaceMode", "full"], steps: acrossAnEarlyStepThenTheLast)
    ]

    static func walkthrough(named name: String) throws -> Walkthrough {
        guard let walkthrough = walkthroughs.first(where: { $0.name == name }) else {
            throw FrameWalkError.unknownScenarios([name])
        }
        return walkthrough
    }
}
#endif
