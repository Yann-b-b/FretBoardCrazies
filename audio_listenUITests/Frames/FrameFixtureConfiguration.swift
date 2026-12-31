#if os(iOS)
import Foundation

struct FrameFixtureConfiguration: Encodable {
    enum Progress: String, Encodable {
        case empty, nearYellowBelt, pathFirstStageNearlyLearned, pathStarted, pathAhead, pathPastFirstBoss, midway, complete
    }

    enum Collection: String, Encodable {
        case none, trophyReady, giftReady, partEarned, allEarned, veteran
    }

    enum Tab: String, Encodable {
        case path, drill, toolbox, progress, achievements, tuner, settings
    }

    enum Tool: String, Encodable {
        case chordChart, scaleExplorer, progression, backingTrack
    }

    enum Microphone: String, Encodable {
        case granted, denied
    }

    struct ScriptedPitch: Encodable {
        let midiNumber: Int
        let centsOffset: Double
        let amplitude: Float
    }

    struct Habit: Encodable {
        var streakDays = 0
        var notificationsDenied = false
    }

    struct Sprint: Encodable {
        let secondsLeft: Int
        let correctCount: Int
        let best: Int
    }

    struct PathOptions: Encodable {
        var unseenLessons = false
        var opensOnNeck = false
        var testedOutStageNumbers: [Int] = []
        var sprintBestsFromStageOne: [Int] = []
        var earStarsAfterFirstBossByTappingThenSaying: [Int] = []
    }

    static let environmentVariable = "FRAME_FIXTURE"

    var progress = Progress.empty
    var collection = Collection.none
    var subscribed = false
    var unseenUnlocks = false
    var startingCombo = 0
    var startingComboOfLaterRuns: Int?
    var clockRate: Double?
    var startingFastAnswers = 0
    var startingTab: Tab? = .drill
    var startingTool: Tool?
    var motion = false
    var showsTouches = false
    var nameNoteOnly = false
    var microphone = Microphone.granted
    var spokenAnswersRefused = false
    var pitches: [ScriptedPitch] = []
    var leftHanded = false
    var tuning: String?
    var customTuning: [Int]?
    var habit: Habit?
    var sprint: Sprint?
    var path: PathOptions?
    var ownsBoardsThroughTrophies = false
    var slowsDownUpTheNeck = false

    func environmentValue() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

struct FrameScenario {
    enum Mode: String {
        case tapping = "I'll tap the fretboard"
        case instrument = "I'm playing an instrument"
    }

    let name: String
    var mode = Mode.tapping
    var fixture = FrameFixtureConfiguration()
    var launchArguments: [String] = []
    var instrument = FrameInstrument.guitar
    var staysOnWelcome = false
    let steps: @MainActor (FrameWalker) throws -> Void
}

struct FrameInstrument {
    let identifier: String
    let openStringSemitones: [Int]
    var startFrets: [Int: Int] = [:]

    static let guitar = FrameInstrument(identifier: "guitar", openStringSemitones: [4, 11, 7, 2, 9, 4])
    static let bass = FrameInstrument(identifier: "bass", openStringSemitones: [7, 2, 9, 4])
    static let ukulele = FrameInstrument(identifier: "ukulele", openStringSemitones: [9, 4, 0, 7])
    static let banjo = FrameInstrument(identifier: "banjo", openStringSemitones: [2, 11, 7, 2, 7], startFrets: [5: 5])
    static let guitarInDropD = FrameInstrument(identifier: "guitar", openStringSemitones: [4, 11, 7, 2, 9, 2])
    static let mandolin = FrameInstrument(identifier: "mandolin", openStringSemitones: [4, 9, 2, 7])

    var stringCount: Int { openStringSemitones.count }

    func fret(forSemitone semitone: Int, onString string: Int) -> Int {
        startFrets[string, default: 0] + ((semitone - openStringSemitones[string - 1]) % 12 + 12) % 12
    }
}
#endif
