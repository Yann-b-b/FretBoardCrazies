import Foundation

struct ValidateNoteUseCase {
    static let octaveFret = 12

    func execute(detected: Note, prompt: DrillPrompt, instrument: Instrument) -> Bool {
        if detected == prompt.targetNote { return true }
        guard prompt.direction == .findPosition else { return false }
        return instrument.note(at: prompt.string, fret: 0) == prompt.targetNote
            && instrument.note(at: prompt.string, fret: Self.octaveFret) == detected
    }
}
