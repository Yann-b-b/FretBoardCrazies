#if os(iOS)
import XCTest

final class WalkthroughUITests: XCTestCase {
    private static let nameVariable = "WALKTHROUGH_NAME"
    private static let leadInSeconds: TimeInterval = 1.0
    private static let answerSettledTimeoutSeconds: TimeInterval = 8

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
            try perform(step, in: app, with: walker)
        }
        app.terminate()
    }

    @MainActor
    private func perform(_ step: WalkthroughStep, in app: XCUIApplication, with walker: FrameWalker) throws {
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
            let correct = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Correct!'")).firstMatch
            for _ in 0..<times {
                try walker.tapCorrectFret()
                guard correct.waitForNonExistence(timeout: Self.answerSettledTimeoutSeconds) else {
                    throw FrameWalkError.actionHadNoEffect("Waiting for the next prompt after a correct answer")
                }
            }
        case .swipeUp:
            app.swipeUp()
        }
    }
}
#endif
