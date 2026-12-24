import Foundation
import Testing
@testable import audio_listen

struct FretRangeTests {
    private func emptyDefaults() -> UserDefaults {
        let suiteName = "FretRangeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func rangesCoverTheExpectedFrets() {
        #expect(FretRange.lowerHalf.frets == 0...5)
        #expect(FretRange.upperHalf.frets == 6...11)
        #expect(FretRange.firstTwelve.frets == 0...11)
    }

    @Test func titlesNameTheFrets() {
        #expect(FretRange.allCases.map(\.title) == ["0–5", "6–11", "0–11"])
    }

    @Test func nothingStoredMeansFirstTwelveFrets() {
        #expect(FretRangeStore(defaults: emptyDefaults()).load() == .firstTwelve)
    }

    @Test func savedRangeIsReadBack() {
        let defaults = emptyDefaults()
        FretRangeStore(defaults: defaults).save(.upperHalf)
        #expect(FretRangeStore(defaults: defaults).load() == .upperHalf)
    }

    @Test func everyRangeOffersAtLeastOneNoteOnEveryStringOfEveryInstrument() {
        for instrument in Instruments.all {
            for range in FretRange.allCases {
                for string in 1...instrument.stringCount {
                    let candidates = SelectNextPromptUseCase(instrument: instrument).candidates(
                        allowedStrings: [string],
                        allowedNoteNames: Set(NoteName.allCases),
                        maxFretInclusive: range.frets.upperBound,
                        minFretInclusive: range.frets.lowerBound
                    )
                    #expect(!candidates.isEmpty, "\(instrument.id) string \(string) has no note in \(range.title)")
                }
            }
        }
    }

    @Test func everyRangeChangesWhichNotesAreAsked() {
        let offered = FretRange.allCases.map { range in
            Set(SelectNextPromptUseCase().candidates(
                allowedStrings: [6],
                allowedNoteNames: Set(NoteName.allCases),
                maxFretInclusive: range.frets.upperBound,
                minFretInclusive: range.frets.lowerBound
            ))
        }
        #expect(Set(offered).count == FretRange.allCases.count)
    }

    @Test func unreadableStoredRangeFallsBackToFirstTwelveFrets() {
        let defaults = emptyDefaults()
        defaults.set("thirteenth", forKey: GameSettingsKeys.fretRange)
        #expect(FretRangeStore(defaults: defaults).load() == .firstTwelve)
    }

    @Test func upperHalfOnlyOffersNotesFromFretsSixToEleven() {
        let candidates = SelectNextPromptUseCase().candidates(
            allowedStrings: [6],
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: 11,
            minFretInclusive: 6
        )
        #expect(Set(candidates.map(\.noteName)) == [.aSharp, .b, .c, .cSharp, .d, .dSharp])
    }

    @Test func promptInTheUpperHalfTargetsTheNoteInsideTheRange() {
        let prompt = SelectNextPromptUseCase(nameNoteProbability: 0).next(
            allowedStrings: [6],
            allowedNoteNames: [.b],
            maxFretInclusive: 11,
            minFretInclusive: 6,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: { 0 }
        )
        #expect(prompt?.targetNote == Instruments.guitar.note(at: 6, fret: 7))
    }

    @Test func excludedNoteIsNotChosenWhenAnotherIsAvailable() {
        let excluded = DrillItemKey(noteName: .e, string: 6)
        let prompt = SelectNextPromptUseCase(nameNoteProbability: 0).next(
            allowedStrings: [6],
            allowedNoteNames: [.e, .a],
            maxFretInclusive: 11,
            excluding: excluded,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: { 0 }
        )
        #expect(prompt?.itemKey == DrillItemKey(noteName: .a, string: 6))
    }

    @Test func excludedNoteIsStillChosenWhenItIsTheOnlyOne() {
        let onlyKey = DrillItemKey(noteName: .e, string: 6)
        let prompt = SelectNextPromptUseCase(nameNoteProbability: 0).next(
            allowedStrings: [6],
            allowedNoteNames: [.e],
            maxFretInclusive: 11,
            excluding: onlyKey,
            stats: [:],
            now: Date(timeIntervalSince1970: 0),
            randomUnit: { 0 }
        )
        #expect(prompt?.itemKey == onlyKey)
    }
}
