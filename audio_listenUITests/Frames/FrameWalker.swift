#if os(iOS)
import XCTest

struct FrameRecord: Encodable {
    let file: String
    let scenario: String
    let frame: String
    let expect: String
    let motionAllowance: Int
}

struct DrillPromptReading {
    let semitone: Int
    let string: Int
}

@MainActor
final class FrameWalker {
    private static let settledSeconds: TimeInterval = 1.0
    private static let rotationSeconds: TimeInterval = 1.5
    private static let elementTimeoutSeconds: TimeInterval = 15
    private static let fretboardColumns = 13.0
    private static let semitonesByName: [String: Int] = [
        "C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5,
        "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11,
        "do": 0, "do#": 1, "ré": 2, "ré#": 3, "mi": 4, "fa": 5,
        "fa#": 6, "sol": 7, "sol#": 8, "la": 9, "la#": 10, "si": 11
    ]

    let app: XCUIApplication
    private let scenario: FrameScenario
    private let outputDirectory: URL
    private(set) var records: [FrameRecord] = []

    init(app: XCUIApplication, scenario: FrameScenario, outputDirectory: URL) {
        self.app = app
        self.scenario = scenario
        self.outputDirectory = outputDirectory
    }

    func capture(
        _ frame: String,
        after delay: TimeInterval = FrameWalker.settledSeconds,
        motionAllowance: Int = 0,
        expect: String
    ) throws {
        if XCUIDevice.shared.orientation != .landscapeLeft {
            XCUIDevice.shared.orientation = .landscapeLeft
            Thread.sleep(forTimeInterval: Self.rotationSeconds)
        }
        Thread.sleep(forTimeInterval: delay)
        let file = "\(scenario.name)--\(frame).png"
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: outputDirectory.appendingPathComponent(file))
        records.append(FrameRecord(file: file, scenario: scenario.name, frame: frame, expect: expect, motionAllowance: motionAllowance))
    }

    func captureWhileCorrect(_ frame: String, after settleSeconds: TimeInterval = 0, motionAllowance: Int = 0, expect: String) throws {
        let success = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Correct!'"))
            .firstMatch
        guard success.waitForExistence(timeout: Self.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("'Correct!' after the answer in scenario \(scenario.name)")
        }
        try capture(frame, after: settleSeconds, motionAllowance: motionAllowance, expect: expect)
        guard success.exists else {
            throw FrameWalkError.stateEndedBeforeCapture("\(scenario.name)--\(frame)")
        }
    }

    func tapButton(_ label: String) throws {
        let button = app.buttons
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", label, label + ","))
            .firstMatch
        guard button.waitForExistence(timeout: Self.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("button '\(label)' in scenario \(scenario.name)")
        }
        button.tap()
    }

    func readPrompt() throws -> DrillPromptReading {
        let prompt = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS 'on string'"))
            .firstMatch
        guard prompt.waitForExistence(timeout: Self.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("find-the-note prompt in scenario \(scenario.name)")
        }
        let words = prompt.label.replacingOccurrences(of: ",", with: "").split(separator: " ")
        guard let noteName = words.first,
              let semitone = Self.semitonesByName[String(noteName)],
              let lastWord = words.last,
              let string = Int(lastWord) else {
            throw FrameWalkError.unreadablePrompt(prompt.label)
        }
        return DrillPromptReading(semitone: semitone, string: string)
    }

    func tapCorrectFret() throws {
        let prompt = try readPrompt()
        try tapFret(scenario.instrument.fret(forSemitone: prompt.semitone, onString: prompt.string), onString: prompt.string)
    }

    func tapWrongFret() throws {
        let prompt = try readPrompt()
        let correct = scenario.instrument.fret(forSemitone: prompt.semitone, onString: prompt.string)
        try tapFret((correct + 2) % 12, onString: prompt.string)
    }

    func skipUntilPromptIsNot(semitone: Int) throws {
        while try readPrompt().semitone == semitone {
            try tapButton("Skip")
        }
    }

    private func tapFret(_ fret: Int, onString string: Int) throws {
        let fretboard = app.descendants(matching: .any)["fretboard"]
        guard fretboard.waitForExistence(timeout: Self.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("fretboard in scenario \(scenario.name)")
        }
        let offset = CGVector(
            dx: (Double(fret) + 0.5) / Self.fretboardColumns,
            dy: Double(string) / Double(scenario.instrument.stringCount + 1)
        )
        fretboard.coordinate(withNormalizedOffset: offset).tap()
    }
}

enum FrameWalkError: Error, CustomStringConvertible {
    case missingElement(String)
    case unreadablePrompt(String)
    case stateEndedBeforeCapture(String)
    case unreadableShard(String)
    case unknownScenarios([String])

    var description: String {
        switch self {
        case .missingElement(let what): "Could not find \(what)"
        case .unreadablePrompt(let label): "Could not read a note and string from prompt '\(label)'"
        case .stateEndedBeforeCapture(let frame): "The success state had already ended when \(frame) was captured"
        case .unreadableShard(let description): "Shard '\(description)' is not 'index/count' with index below count"
        case .unknownScenarios(let names): "The catalogue has no scenarios named \(names.joined(separator: ", "))"
        }
    }
}
#endif
