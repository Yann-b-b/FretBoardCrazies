#if os(iOS)
import XCTest

final class FrameWalkUITests: XCTestCase {
    private static let outputDirectoryVariable = "FRAME_WALK_DIR"
    private static let catalogueFileName = "catalogue.json"

    override func setUpWithError() throws {
        continueAfterFailure = true
        guard ProcessInfo.processInfo.environment[Self.outputDirectoryVariable] != nil else {
            throw XCTSkip("Set TEST_RUNNER_\(Self.outputDirectoryVariable) to capture the frame catalogue")
        }
    }

    @MainActor
    func testCaptureCatalogueInLightAppearance() throws {
        try captureCatalogue(appearance: .light, folder: "light")
    }

    @MainActor
    func testCaptureCatalogueInDarkAppearance() throws {
        try captureCatalogue(appearance: .dark, folder: "dark")
    }

    @MainActor
    private func captureCatalogue(appearance: XCUIDevice.Appearance, folder: String) throws {
        let root = try XCTUnwrap(ProcessInfo.processInfo.environment[Self.outputDirectoryVariable])
        let outputDirectory = URL(fileURLWithPath: root, isDirectory: true).appendingPathComponent(folder, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        XCUIDevice.shared.appearance = appearance

        var records: [FrameRecord] = []
        for scenario in FrameCatalogue.scenarios {
            XCUIDevice.shared.orientation = .landscapeLeft
            let app = XCUIApplication()
            app.launchEnvironment[FrameFixtureConfiguration.environmentVariable] = try scenario.fixture.environmentValue()
            app.launchArguments = scenario.launchArguments
            app.launch()
            let walker = FrameWalker(app: app, scenario: scenario, outputDirectory: outputDirectory)
            do {
                if !scenario.staysOnWelcome {
                    try walker.tapButton(scenario.mode.rawValue)
                }
                try scenario.steps(walker)
            } catch {
                XCTFail("Scenario '\(scenario.name)' (\(folder)) stopped early: \(error)")
            }
            records.append(contentsOf: walker.records)
            app.terminate()
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(records).write(to: outputDirectory.appendingPathComponent(Self.catalogueFileName))
    }
}
#endif
