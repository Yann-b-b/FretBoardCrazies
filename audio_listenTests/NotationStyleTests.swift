import Foundation
import Testing
@testable import audio_listen

struct NotationStyleTests {
    private func emptyDefaults() -> UserDefaults {
        let suiteName = "NotationStyleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func solfegeNamesCoverAllTwelveNotes() {
        #expect(NoteName.allCases.map { $0.displayName(style: .solfege) } == [
            "do", "do#", "ré", "ré#", "mi", "fa", "fa#", "sol", "sol#", "la", "la#", "si"
        ])
    }

    @Test func lettersStyleMatchesTheExistingNames() {
        #expect(NoteName.allCases.map { $0.displayName(style: .letters) } == NoteName.allCases.map(\.displayName))
    }

    @Test func octaveFollowsTheNoteNameInBothStyles() {
        let a4 = Note(.a, octave: 4)
        #expect(a4.displayName(style: .letters) == "A4")
        #expect(a4.displayName(style: .solfege) == "la4")
    }

    @Test func frenchDeviceDefaultsToSolfege() {
        #expect(NotationStyleStore(defaults: emptyDefaults(), preferredLanguageCode: "fr").load() == .solfege)
    }

    @Test func englishDeviceDefaultsToLetters() {
        #expect(NotationStyleStore(defaults: emptyDefaults(), preferredLanguageCode: "en").load() == .letters)
    }

    @Test func unknownLanguageDefaultsToLetters() {
        #expect(NotationStyleStore(defaults: emptyDefaults(), preferredLanguageCode: nil).load() == .letters)
    }

    @Test func storedChoiceBeatsTheDeviceLanguage() {
        let defaults = emptyDefaults()
        NotationStyleStore(defaults: defaults, preferredLanguageCode: "fr").save(.letters)
        #expect(NotationStyleStore(defaults: defaults, preferredLanguageCode: "fr").load() == .letters)
    }

    @Test func invalidStoredValueFallsBackToTheDeviceLanguage() {
        let defaults = emptyDefaults()
        defaults.set("neumes", forKey: NotationStyleStore.userDefaultsKey)
        #expect(NotationStyleStore(defaults: defaults, preferredLanguageCode: "it").load() == .solfege)
    }

    @Test func stringLabelsFollowTheStyle() {
        #expect(Instruments.guitar.singleStringChoices(style: .solfege).map(\.label) == [
            "Low mi", "la", "ré", "sol", "si", "High mi"
        ])
        #expect(Instruments.bass.cumulativeStringChoices(style: .solfege).first?.label == "mi · la")
    }
}
