import Foundation
import Testing
@testable import audio_listen

struct SelectNextPromptUseCaseTests {
    private let useCase = SelectNextPromptUseCase()

    private func makeRolls(_ values: [Double]) -> () -> Double {
        var remaining = values
        return {
            guard !remaining.isEmpty else { return 0.99 }
            return remaining.removeFirst()
        }
    }

    @Test func singleNoteFocusAlwaysTargetsThatNote() {
        for step in 0..<20 {
            let roll = Double(step) / 20.0
            let prompt = useCase.next(
                allowedStrings: [0, 1, 2, 3, 4, 5],
                allowedNoteNames: [.e],
                maxFretInclusive: 11,
                stats: [:],
                now: Date(timeIntervalSince1970: 0),
                randomUnit: makeRolls([roll, roll])
            )
            #expect(prompt?.targetNote.name == .e)
        }
    }

    @Test func singleNoteFocusNeverAsksToNameTheNote() {
        let prompt = useCase.next(
            allowedStrings: [0, 1, 2, 3, 4, 5],
            allowedNoteNames: [.e],
            maxFretInclusive: 11,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: makeRolls([0.0, 0.5])
        )
        #expect(prompt?.direction == .findPosition)
    }

    @Test func multipleNotesStillAskToNameTheNote() {
        let prompt = useCase.next(
            allowedStrings: [0, 1, 2, 3, 4, 5],
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: 11,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: makeRolls([0.0, 0.5])
        )
        #expect(prompt?.direction == .nameNote)
    }
}
