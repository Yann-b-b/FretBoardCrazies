#if os(iOS)
import XCTest

final class ScreenWalkUITests: XCTestCase {
    private static let outputDirectoryVariable = "SCREEN_WALK_DIR"
    private static let settleSeconds: TimeInterval = 1.0
    private static let scrollingTabTitles: Set<String> = ["Progress", "Settings"]

    private var outputDirectory: URL!
    private var shotIndex = 0

    override func setUpWithError() throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment[Self.outputDirectoryVariable] else {
            throw XCTSkip("Set TEST_RUNNER_\(Self.outputDirectoryVariable) to capture a screen walk")
        }
        outputDirectory = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
    }

    @MainActor
    func testWalkEveryShippingScreen() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launch()

        try capture("welcome")

        let tapMode = app.buttons["I'll tap the fretboard"]
        if tapMode.waitForExistence(timeout: 5) {
            tapMode.tap()
        }
        try capture("drill-setup")

        let start = app.buttons["Start"]
        if start.waitForExistence(timeout: 5) {
            start.tap()
            try capture("drill-active")
            let end = app.buttons["End"]
            if end.waitForExistence(timeout: 5) {
                end.tap()
                try capture("drill-ended")
            }
        }

        for tabTitle in ["Progress", "Tuner", "Settings", "Drill"] {
            let tab = app.buttons[tabTitle]
            guard tab.waitForExistence(timeout: 5) else {
                XCTFail("Nav rail button '\(tabTitle)' not found")
                continue
            }
            tab.tap()
            try capture(tabTitle.lowercased())
            if Self.scrollingTabTitles.contains(tabTitle) {
                app.swipeUp()
                try capture("\(tabTitle.lowercased())-scrolled")
            }
        }
    }

    private func capture(_ name: String) throws {
        Thread.sleep(forTimeInterval: Self.settleSeconds)
        shotIndex += 1
        let fileName = String(format: "%02d-%@.png", shotIndex, name)
        let image = XCUIScreen.main.screenshot().pngRepresentation
        try image.write(to: outputDirectory.appendingPathComponent(fileName))
    }
}
#endif
