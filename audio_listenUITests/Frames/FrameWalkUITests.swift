#if os(iOS)
import XCTest

final class FrameWalkUITests: XCTestCase {
    private static let outputDirectoryVariable = "FRAME_WALK_DIR"
    private static let appearanceVariable = "FRAME_WALK_APPEARANCE"
    private static let shardVariable = "FRAME_WALK_SHARD"
    private static let onlyScenariosVariable = "FRAME_WALK_ONLY"
    private static let englishLocaleArguments = ["-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]

    override func setUpWithError() throws {
        continueAfterFailure = true
        guard ProcessInfo.processInfo.environment[Self.outputDirectoryVariable] != nil else {
            throw XCTSkip("Set TEST_RUNNER_\(Self.outputDirectoryVariable) to capture the frame catalogue")
        }
    }

    @MainActor
    func testCaptureCatalogue() throws {
        let environment = ProcessInfo.processInfo.environment
        let root = try XCTUnwrap(environment[Self.outputDirectoryVariable])
        let folder = try XCTUnwrap(environment[Self.appearanceVariable], "\(Self.appearanceVariable) names the appearance the simulator was put in")
        let shard = try FrameShard(try XCTUnwrap(environment[Self.shardVariable], "\(Self.shardVariable) is 'index/count'"))
        let scenarios = try FrameCatalogue.scenarios(named: environment[Self.onlyScenariosVariable, default: ""])
        let outputDirectory = URL(fileURLWithPath: root, isDirectory: true).appendingPathComponent(folder, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

        var records: [FrameRecord] = []
        for scenario in shard.share(of: scenarios) {
            XCUIDevice.shared.orientation = .landscapeLeft
            let app = XCUIApplication()
            app.launchEnvironment[FrameFixtureConfiguration.environmentVariable] = try scenario.fixture.environmentValue()
            app.launchArguments = Self.englishLocaleArguments + scenario.launchArguments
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
        try encoder.encode(records).write(to: outputDirectory.appendingPathComponent("catalogue-\(shard.index).json"))
    }
}

struct FrameShard {
    let index: Int
    let count: Int

    init(_ description: String) throws {
        let parts = description.split(separator: "/").compactMap { Int($0) }
        guard parts.count == 2, parts[1] > 0, (0..<parts[1]).contains(parts[0]) else {
            throw FrameWalkError.unreadableShard(description)
        }
        index = parts[0]
        count = parts[1]
    }

    func share<Element>(of elements: [Element]) -> [Element] {
        elements.enumerated().filter { $0.offset % count == index }.map(\.element)
    }
}
#endif
