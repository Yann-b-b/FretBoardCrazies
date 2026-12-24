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
        let guitar = Instruments.guitar
        #expect(FretRange.lowerHalf.frets(on: guitar) == 0...5)
        #expect(FretRange.upperHalf.frets(on: guitar) == 6...11)
        #expect(FretRange.firstTwelve.frets(on: guitar) == 0...11)
        #expect(FretRange.wholeNeck.frets(on: guitar) == 0...guitar.fretCount)
    }

    @Test func titlesNameTheFrets() {
        #expect(FretRange.allCases.map(\.title) == ["0–5", "6–11", "0–11", "All"])
    }

    @Test func nothingStoredMeansFirstTwelveFrets() {
        #expect(FretRangeStore(defaults: emptyDefaults()).load() == .firstTwelve)
    }

    @Test func oldLimitSwitchTurnedOffMeansWholeNeck() {
        let defaults = emptyDefaults()
        defaults.set(false, forKey: GameSettingsKeys.limitFretsToTwelve)
        #expect(FretRangeStore(defaults: defaults).load() == .wholeNeck)
    }

    @Test func oldLimitSwitchLeftOnMeansFirstTwelveFrets() {
        let defaults = emptyDefaults()
        defaults.set(true, forKey: GameSettingsKeys.limitFretsToTwelve)
        #expect(FretRangeStore(defaults: defaults).load() == .firstTwelve)
    }

    @Test func savedRangeBeatsTheOldLimitSwitch() {
        let defaults = emptyDefaults()
        defaults.set(false, forKey: GameSettingsKeys.limitFretsToTwelve)
        FretRangeStore(defaults: defaults).save(.upperHalf)
        #expect(FretRangeStore(defaults: defaults).load() == .upperHalf)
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
