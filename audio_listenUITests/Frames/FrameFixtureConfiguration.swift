#if os(iOS)
import Foundation

struct FrameFixtureConfiguration: Encodable {
    enum Progress: String, Encodable {
        case empty, nearYellowBelt, midway
    }

    enum Microphone: String, Encodable {
        case granted, denied
    }

    struct ScriptedPitch: Encodable {
        let midiNumber: Int
        let centsOffset: Double
        let amplitude: Float
    }

    static let environmentVariable = "FRAME_FIXTURE"

    var progress = Progress.empty
    var startingCombo = 0
    var nameNoteOnly = false
    var microphone = Microphone.granted
    var pitches: [ScriptedPitch] = []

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

    static let guitar = FrameInstrument(identifier: "guitar", openStringSemitones: [4, 11, 7, 2, 9, 4])
    static let bass = FrameInstrument(identifier: "bass", openStringSemitones: [7, 2, 9, 4])

    var stringCount: Int { openStringSemitones.count }

    func fret(forSemitone semitone: Int, onString string: Int) -> Int {
        ((semitone - openStringSemitones[string - 1]) % 12 + 12) % 12
    }
}
#endif
