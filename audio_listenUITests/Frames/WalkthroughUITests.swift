#if os(iOS)
import XCTest

final class WalkthroughUITests: XCTestCase {
    private static let nameVariable = "WALKTHROUGH_NAME"
    private static let leadInSeconds: TimeInterval = 2.5
    private static let nextPromptTimeoutSeconds: TimeInterval = 10
    private static let nextPromptPollSeconds: TimeInterval = 0.2

    override func setUpWithError() throws {
        continueAfterFailure = false
        guard ProcessInfo.processInfo.environment[Self.nameVariable] != nil else {
            throw XCTSkip("Set TEST_RUNNER_\(Self.nameVariable) to perform a walkthrough for recording")
        }
    }

    @MainActor
    func testPerformWalkthrough() throws {
        let name = try XCTUnwrap(ProcessInfo.processInfo.environment[Self.nameVariable])
        let walkthrough = try WalkthroughCatalogue.walkthrough(named: name)
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchEnvironment[FrameFixtureConfiguration.environmentVariable] = try walkthrough.fixture.environmentValue()
        app.launchArguments = walkthrough.launchArguments
        app.launch()
        Thread.sleep(forTimeInterval: Self.leadInSeconds)
        let scenario = FrameScenario(name: walkthrough.name, mode: walkthrough.mode, instrument: walkthrough.instrument) { _ in }
        let walker = FrameWalker(app: app, scenario: scenario, outputDirectory: FileManager.default.temporaryDirectory)
        for step in walkthrough.steps {
            try perform(step, of: walkthrough, in: app, with: walker)
        }
        app.terminate()
    }

    @MainActor
    private func perform(_ step: WalkthroughStep, of walkthrough: Walkthrough, in app: XCUIApplication, with walker: FrameWalker) throws {
        switch step {
        case .pause(let seconds):
            Thread.sleep(forTimeInterval: seconds)
        case .tap(let label, let effect):
            try walker.tapButton(label, effect: effect)
        case .tapWithoutWaiting(let label):
            let button = app.buttons.matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", label, label + ",")).firstMatch
            guard button.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
                throw FrameWalkError.missingElement("button '\(label)' in walkthrough")
            }
            button.tap()
        case .answerCorrectly(let times):
            var asked = try walker.readPrompt()
            for _ in 0..<times {
                try walker.tapFret(walkthrough.instrument.fret(forSemitone: asked.semitone, onString: asked.string), onString: asked.string)
                asked = try promptFollowing(asked, with: walker)
            }
        case .swipeUp:
            app.swipeUp()
        }
    }

    @MainActor
    private func promptFollowing(_ asked: DrillPromptReading, with walker: FrameWalker) throws -> DrillPromptReading {
        let deadline = Date().addingTimeInterval(Self.nextPromptTimeoutSeconds)
        while Date() < deadline {
            let shown = try walker.readPrompt()
            if shown.semitone != asked.semitone || shown.string != asked.string { return shown }
            Thread.sleep(forTimeInterval: Self.nextPromptPollSeconds)
        }
        throw FrameWalkError.actionHadNoEffect("Waiting for the next prompt after a correct answer")
    }
}
#endif
