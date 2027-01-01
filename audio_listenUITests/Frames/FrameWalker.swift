#if os(iOS)
import XCTest

struct FrameRecord: Encodable {
    let file: String
    let scenario: String
    let frame: String
    let expect: String
}

struct DrillPromptReading {
    let semitone: Int
    let string: Int
}

enum ExpectedEffect {
    case shows(String)
    case hides(String)
    case selectsTheButton
    case changesThePicture
}

enum FrameWalkTiming {
    static let settledSeconds: TimeInterval = 1.0
    static let systemChromeFadedSeconds: TimeInterval = 2.5
    static let rotationSeconds: TimeInterval = 1.5
    static let elementTimeoutSeconds: TimeInterval = 15
    static let effectTimeoutSeconds: TimeInterval = 5
    static let stillnessPollSeconds: TimeInterval = 0.25
    static let stillnessTimeoutSeconds: TimeInterval = 10
    static let actionAttempts = 2
    static let longestPageInDrags = 24
    static let stillDragsThatMeanThePageEnded = 2
    static let longestDragPoints: CGFloat = 240
    static let dragSlopPoints: CGFloat = 10
    static let dragStepPoints: CGFloat = 20
    static let repeatedDrags = 2
    static let dragPressSeconds: TimeInterval = 0.1
    static let dragHoldSeconds: TimeInterval = 0.3
}

@MainActor
final class FrameWalker {
    private static let fretboardColumns = 13.0
    private static let dragStart = CGVector(dx: 0.55, dy: 0.86)
    private static let switchKnob = CGVector(dx: 0.96, dy: 0.5)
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

    func capture(_ frame: String, after settleSeconds: TimeInterval = FrameWalkTiming.settledSeconds, expect: String) throws {
        if XCUIDevice.shared.orientation != .landscapeLeft {
            XCUIDevice.shared.orientation = .landscapeLeft
            Thread.sleep(forTimeInterval: FrameWalkTiming.rotationSeconds)
        }
        let file = "\(scenario.name)--\(frame).png"
        try stillPicture(after: settleSeconds).write(to: outputDirectory.appendingPathComponent(file))
        records.append(FrameRecord(file: file, scenario: scenario.name, frame: frame, expect: expect))
    }

    func captureWhileCorrect(_ frame: String, expect: String) throws {
        guard successStatus.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("'Correct!' after the answer in scenario \(scenario.name)")
        }
        try capture(frame, after: 0, expect: expect)
        guard successStatus.exists else {
            throw FrameWalkError.stateEndedBeforeCapture("\(scenario.name)--\(frame)")
        }
    }

    func tapButton(_ label: String, effect: ExpectedEffect) throws {
        let tapped = button(label)
        guard tapped.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("button '\(label)' in scenario \(scenario.name)")
        }
        try perform("Tapping '\(label)'", { tapped.tap() }, until: try arrival(of: effect, afterTapping: tapped))
    }

    func turnOnSwitch(_ label: String) throws {
        let row = app.switches.matching(NSPredicate(format: "label BEGINSWITH %@", label)).firstMatch
        guard row.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("switch '\(label)' in scenario \(scenario.name)")
        }
        let control = row.switches.firstMatch
        try perform("Turning on '\(label)'", { control.tap() }) {
            self.wait(for: FrameWalkTiming.effectTimeoutSeconds) { row.value as? String == "1" }
        }
    }

    func tapSwitch(_ label: String, effect: ExpectedEffect) throws {
        let tapped = app.switches
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", label, label + ","))
            .firstMatch
        guard tapped.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds), tapped.isHittable else {
            throw FrameWalkError.missingElement("switch '\(label)' on screen in scenario \(scenario.name)")
        }
        let knob = tapped.coordinate(withNormalizedOffset: Self.switchKnob)
        try perform("Switching '\(label)'", { knob.tap() }, until: try arrival(of: effect, afterTapping: tapped))
    }

    func scrollToEnd() throws {
        var dragsInARowThatMovedNothing = 0
        for _ in 0..<FrameWalkTiming.longestPageInDrags {
            let positionsBeforeDrag = try scrollingContentPositions()
            drag(upBy: FrameWalkTiming.longestDragPoints)
            _ = try stillPicture(after: 0)
            let moved = try distanceScrolled(from: positionsBeforeDrag, to: try scrollingContentPositions())
            dragsInARowThatMovedNothing = moved == 0 ? dragsInARowThatMovedNothing + 1 : 0
            if dragsInARowThatMovedNothing == FrameWalkTiming.stillDragsThatMeanThePageEnded { return }
        }
        throw FrameWalkError.scrollMissedItsTarget("Scrolling to the end of the page in scenario \(scenario.name) never reached it")
    }

    func scrollDown(points: CGFloat) throws {
        guard points > 0, points.truncatingRemainder(dividingBy: FrameWalkTiming.dragStepPoints) == 0 else {
            throw FrameWalkError.scrollMissedItsTarget(
                "A scroll of \(points) points in scenario \(scenario.name) is not a whole number of \(Int(FrameWalkTiming.dragStepPoints))-point drag steps"
            )
        }
        var travelled: CGFloat = 0
        let fewestDrags = Int((points / FrameWalkTiming.longestDragPoints).rounded(.up))
        for _ in 0..<fewestDrags + FrameWalkTiming.repeatedDrags {
            let remaining = points - travelled
            if remaining == 0 { return }
            guard remaining > 0 else { break }
            let positionsBeforeDrag = try scrollingContentPositions()
            drag(upBy: min(remaining, FrameWalkTiming.longestDragPoints))
            _ = try stillPicture(after: 0)
            travelled += try distanceScrolled(from: positionsBeforeDrag, to: try scrollingContentPositions())
        }
        if travelled == points { return }
        throw FrameWalkError.scrollMissedItsTarget(
            "Scrolling down \(Int(points)) points in scenario \(scenario.name) ended \(Int(travelled)) points down"
        )
    }

    private func drag(upBy points: CGFloat) {
        let start = app.coordinate(withNormalizedOffset: Self.dragStart)
        let end = start.withOffset(CGVector(dx: 0, dy: -(points + FrameWalkTiming.dragSlopPoints)))
        start.press(
            forDuration: FrameWalkTiming.dragPressSeconds,
            thenDragTo: end,
            withVelocity: .slow,
            thenHoldForDuration: FrameWalkTiming.dragHoldSeconds
        )
    }

    private func scrollingContentPositions() throws -> [String: CGFloat] {
        let scrollViews = Self.descendants(of: try app.snapshot()).filter { $0.elementType == .scrollView }
        guard let page = scrollViews.max(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }) else {
            throw FrameWalkError.missingElement("a scrolling page in scenario \(scenario.name)")
        }
        var positions: [String: CGFloat] = [:]
        var repeatedKeys: Set<String> = []
        for element in Self.descendants(of: page) where !element.label.isEmpty {
            let key = "\(element.elementType.rawValue)|\(element.label)"
            if positions.updateValue(element.frame.minY, forKey: key) != nil { repeatedKeys.insert(key) }
        }
        return positions.filter { !repeatedKeys.contains($0.key) }
    }

    private func distanceScrolled(from before: [String: CGFloat], to after: [String: CGFloat]) throws -> CGFloat {
        let moves = before.compactMap { key, position in after[key].map { (position - $0).rounded() } }
        let countsByMove = Dictionary(grouping: moves, by: { $0 }).mapValues(\.count)
        guard let commonest = countsByMove.max(by: { $0.value < $1.value }) else {
            throw FrameWalkError.missingElement("a labelled element to measure the scroll by in scenario \(scenario.name)")
        }
        return commonest.key
    }

    private static func descendants(of element: XCUIElementSnapshot) -> [XCUIElementSnapshot] {
        element.children.flatMap { [$0] + descendants(of: $0) }
    }

    private static let findNotePromptIdentifierPrefix = "find-note-prompt-string-"

    func readPrompt() throws -> DrillPromptReading {
        let prompt = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", Self.findNotePromptIdentifierPrefix))
            .firstMatch
        guard prompt.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("find-the-note prompt in scenario \(scenario.name)")
        }
        let words = prompt.label.replacingOccurrences(of: ",", with: "").split(separator: " ")
        guard let semitone = words.lazy.compactMap({ Self.semitonesByName[String($0)] }).first,
              let string = Int(prompt.identifier.dropFirst(Self.findNotePromptIdentifierPrefix.count)) else {
            throw FrameWalkError.unreadablePrompt(prompt.label)
        }
        return DrillPromptReading(semitone: semitone, string: string)
    }

    func tapCorrectFret() throws {
        let prompt = try readPrompt()
        let fret = scenario.instrument.fret(forSemitone: prompt.semitone, onString: prompt.string)
        let success = successStatus
        try perform("Tapping the correct fret", { try tapFret(fret, onString: prompt.string) }) {
            success.waitForExistence(timeout: FrameWalkTiming.effectTimeoutSeconds)
        }
    }

    func tapCorrectFretMovingStraightOn() throws {
        let prompt = try readPrompt()
        let fret = scenario.instrument.fret(forSemitone: prompt.semitone, onString: prompt.string)
        try perform(
            "Tapping the correct fret in a sprint",
            { try tapFret(fret, onString: prompt.string) },
            until: try pictureChange()
        )
    }

    private static let earPromptIdentifierPrefix = "ear-prompt-string-"
    private static let noteAnswerIdentifierPrefix = "note-answer-"
    private static let findThemAllPromptIdentifier = "find-them-all-prompt"
    private static let intervalPromptIdentifierPrefix = "interval-prompt-answer-"

    private func readEarAnswer() throws -> Int {
        let prompt = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", Self.earPromptIdentifierPrefix))
            .firstMatch
        guard prompt.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("by-ear prompt in scenario \(scenario.name)")
        }
        guard let semitone = prompt.identifier.components(separatedBy: "-note-").last.flatMap({ Int($0) }) else {
            throw FrameWalkError.unreadablePrompt(prompt.identifier)
        }
        return semitone
    }

    private func noteAnswerButton(semitone: Int) throws -> XCUIElement {
        let button = app.buttons["\(Self.noteAnswerIdentifierPrefix)\(semitone)"]
        guard button.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("answer button \(semitone) in scenario \(scenario.name)")
        }
        return button
    }

    func pickTheNoteHeard() throws {
        let button = try noteAnswerButton(semitone: try readEarAnswer())
        let success = successStatus
        try perform("Picking the note heard", { button.tap() }) {
            success.waitForExistence(timeout: FrameWalkTiming.effectTimeoutSeconds)
        }
    }

    func pickAWrongNoteForTheNoteHeard() throws {
        let answer = try readEarAnswer()
        let wrongButtons = (0..<12).filter { $0 != answer }.map { app.buttons["\(Self.noteAnswerIdentifierPrefix)\($0)"] }
        guard let button = wrongButtons.first(where: \.exists) else {
            throw FrameWalkError.missingElement("a wrong answer button in scenario \(scenario.name)")
        }
        try perform("Picking a wrong note by ear", { button.tap() }, until: try pictureChange())
    }

    private func placesOfTheNoteToFind() throws -> [(string: Int, fret: Int)] {
        let prompt = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", Self.findThemAllPromptIdentifier))
            .firstMatch
        guard prompt.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("find-them-all prompt in scenario \(scenario.name)")
        }
        let words = prompt.label.replacingOccurrences(of: ",", with: "").split(separator: " ")
        guard let semitone = words.lazy.compactMap({ Self.semitonesByName[String($0)] }).first else {
            throw FrameWalkError.unreadablePrompt(prompt.label)
        }
        return (1...scenario.instrument.stringCount).reversed().map { string in
            (string, scenario.instrument.fret(forSemitone: semitone, onString: string))
        }
    }

    func tapPlacesOfTheNoteToFind(first count: Int) throws {
        for place in try placesOfTheNoteToFind().prefix(count) {
            try perform("Tapping a place of the note to find", { try tapFret(place.fret, onString: place.string) }, until: try pictureChange())
        }
    }

    func tapTheRemainingPlacesOfTheNoteToFind(after alreadyFound: Int) throws {
        for place in try placesOfTheNoteToFind().dropFirst(alreadyFound) {
            try perform("Tapping a place of the note to find", { try tapFret(place.fret, onString: place.string) }, until: try pictureChange())
        }
    }

    func findEveryPlace(ofTheNext noteCount: Int) throws {
        for _ in 0..<noteCount {
            try tapPlacesOfTheNoteToFind(first: scenario.instrument.stringCount)
        }
    }

    func answerByEarAndMoveOn(times questionCount: Int) throws {
        for _ in 0..<questionCount {
            try pickTheNoteHeard()
            try tapButton("Next", effect: .changesThePicture)
        }
    }

    private func placeOfTheIntervalAsked() throws -> (string: Int, fret: Int) {
        let prompt = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", Self.intervalPromptIdentifierPrefix))
            .firstMatch
        guard prompt.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("interval prompt in scenario \(scenario.name)")
        }
        let numbers = prompt.identifier.dropFirst(Self.intervalPromptIdentifierPrefix.count).split(separator: "-").compactMap { Int($0) }
        guard numbers.count == 2 else {
            throw FrameWalkError.unreadablePrompt(prompt.identifier)
        }
        return (numbers[0], numbers[1])
    }

    func tapTheIntervalAsked() throws {
        let place = try placeOfTheIntervalAsked()
        let success = successStatus
        try perform("Tapping the interval asked", { try tapFret(place.fret, onString: place.string) }) {
            success.waitForExistence(timeout: FrameWalkTiming.effectTimeoutSeconds)
        }
    }

    func tapAPlaceThatIsNotTheIntervalAsked() throws {
        let place = try placeOfTheIntervalAsked()
        let wrongFret = place.fret == 0 ? 1 : place.fret - 1
        try perform("Tapping a place that is not the interval", { try tapFret(wrongFret, onString: place.string) }, until: try pictureChange())
    }

    func findIntervalsAndMoveOn(times questionCount: Int) throws {
        for _ in 0..<questionCount {
            try tapTheIntervalAsked()
            try tapButton("Next", effect: .changesThePicture)
        }
    }

    func tapAPlaceThatIsNotTheNoteToFind() throws {
        let place = try placesOfTheNoteToFind()[0]
        try perform("Tapping a wrong place", { try tapFret((place.fret + 1) % 12, onString: place.string) }, until: try pictureChange())
    }

    func tapWrongFret() throws {
        let prompt = try readPrompt()
        let correct = scenario.instrument.fret(forSemitone: prompt.semitone, onString: prompt.string)
        try perform(
            "Tapping a wrong fret",
            { try tapFret((correct + 2) % 12, onString: prompt.string) },
            until: try pictureChange()
        )
    }

    func moveOnUntilPromptIsNot(semitone: Int) throws {
        while try readPrompt().semitone == semitone {
            try tapButton("Next", effect: .changesThePicture)
        }
    }

    private var successStatus: XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Correct!'"))
            .firstMatch
    }

    private func button(_ label: String) -> XCUIElement {
        app.buttons
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", label, label + ","))
            .firstMatch
    }

    private func perform(_ description: String, _ action: () throws -> Void, until effectArrived: () -> Bool) throws {
        for _ in 0..<FrameWalkTiming.actionAttempts {
            try action()
            if effectArrived() { return }
        }
        throw FrameWalkError.actionHadNoEffect("\(description) in scenario \(scenario.name)")
    }

    private func arrival(of effect: ExpectedEffect, afterTapping tapped: XCUIElement) throws -> () -> Bool {
        switch effect {
        case .shows(let label):
            let shown = button(label)
            return { shown.waitForExistence(timeout: FrameWalkTiming.effectTimeoutSeconds) }
        case .hides(let label):
            let hidden = button(label)
            return { hidden.waitForNonExistence(timeout: FrameWalkTiming.effectTimeoutSeconds) }
        case .selectsTheButton:
            return { self.wait(for: FrameWalkTiming.effectTimeoutSeconds) { tapped.isSelected } }
        case .changesThePicture:
            return try pictureChange()
        }
    }

    private func pictureChange() throws -> () -> Bool {
        let pictureBefore = try stillPicture(after: 0)
        return { self.wait(for: FrameWalkTiming.effectTimeoutSeconds) { self.picture() != pictureBefore } }
    }

    private func wait(for timeout: TimeInterval, until condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: FrameWalkTiming.stillnessPollSeconds)
        }
        return condition()
    }

    private func picture() -> Data {
        XCUIScreen.main.screenshot().pngRepresentation
    }

    private func stillPicture(after settleSeconds: TimeInterval) throws -> Data {
        Thread.sleep(forTimeInterval: settleSeconds)
        let deadline = Date().addingTimeInterval(FrameWalkTiming.stillnessTimeoutSeconds)
        var earlier = picture()
        while Date() < deadline {
            Thread.sleep(forTimeInterval: FrameWalkTiming.stillnessPollSeconds)
            let later = picture()
            if later == earlier { return later }
            earlier = later
        }
        throw FrameWalkError.pictureKeptMoving(scenario.name)
    }

    func tapFret(_ fret: Int, onString string: Int) throws {
        let fretboard = app.descendants(matching: .any)["fretboard"]
        guard fretboard.waitForExistence(timeout: FrameWalkTiming.elementTimeoutSeconds) else {
            throw FrameWalkError.missingElement("fretboard in scenario \(scenario.name)")
        }
        let distanceFromHead = (Double(fret) + 0.5) / Self.fretboardColumns
        let offset = CGVector(
            dx: scenario.fixture.leftHanded ? 1 - distanceFromHead : distanceFromHead,
            dy: Double(string) / Double(scenario.instrument.stringCount + 1)
        )
        fretboard.coordinate(withNormalizedOffset: offset).tap()
    }
}

enum FrameWalkError: Error, CustomStringConvertible {
    case missingElement(String)
    case unreadablePrompt(String)
    case stateEndedBeforeCapture(String)
    case actionHadNoEffect(String)
    case pictureKeptMoving(String)
    case scrollMissedItsTarget(String)
    case unreadableShard(String)
    case unknownScenarios([String])

    var description: String {
        switch self {
        case .missingElement(let what): "Could not find \(what)"
        case .unreadablePrompt(let label): "Could not read a note and string from prompt '\(label)'"
        case .stateEndedBeforeCapture(let frame): "The success state had already ended when \(frame) was captured"
        case .actionHadNoEffect(let action): "\(action) had no effect, even when repeated"
        case .pictureKeptMoving(let scenario): "The screen never came to rest in scenario \(scenario)"
        case .scrollMissedItsTarget(let scroll): "\(scroll)"
        case .unreadableShard(let description): "Shard '\(description)' is not 'index/count' with index below count"
        case .unknownScenarios(let names): "The catalogue has no scenarios named \(names.joined(separator: ", "))"
        }
    }
}
#endif
