import Foundation
import Testing
@testable import audio_listen

struct FretPositionTests {
    @Test func openStringReadsAsOpen() {
        #expect(FretPosition(string: 6, fret: 0).displayString == "String 6, Open")
    }

    @Test func frettedPositionNamesItsFret() {
        #expect(FretPosition(string: 2, fret: 7).displayString == "String 2, Fret 7")
    }

    @Test func positionsCompareByStringAndFret() {
        #expect(FretPosition(string: 3, fret: 5) == FretPosition(string: 3, fret: 5))
        #expect(FretPosition(string: 3, fret: 5) != FretPosition(string: 5, fret: 3))
        #expect(Set([FretPosition(string: 1, fret: 1), FretPosition(string: 1, fret: 1)]).count == 1)
    }
}

struct NoteTests {
    @Test func displayNameJoinsNameAndOctave() {
        #expect(Note(.a, octave: 4).displayName == "A4")
        #expect(Note(.cSharp, octave: 3).displayName == "C#3")
    }

    @Test func midiNumbersFollowTheStandard() {
        #expect(Note(.a, octave: 4).midiNumber == 69)
        #expect(Note(.c, octave: 4).midiNumber == 60)
        #expect(Note(.e, octave: 2).midiNumber == 40)
        #expect(Note(.c, octave: -1).midiNumber == 0)
    }

    @Test func frequenciesAreEqualTemperedFromA440() {
        #expect(Note(.a, octave: 4).frequency == 440)
        #expect(abs(Note(.a, octave: 2).frequency - 110) < 0.0001)
        #expect(abs(Note(.e, octave: 2).frequency - 82.4069) < 0.001)
        #expect(abs(Note(.c, octave: 4).frequency - 261.6256) < 0.001)
    }

    @Test func everyMidiNumberRoundTripsThroughANote() {
        for midiNumber in 0...127 {
            #expect(Note.from(midiNumber: midiNumber)?.midiNumber == midiNumber)
        }
    }

    @Test func midiNumbersOutsideTheRangeGiveNoNote() {
        #expect(Note.from(midiNumber: -1) == nil)
        #expect(Note.from(midiNumber: 128) == nil)
    }

    @Test func noteNamesCoverTheTwelveSemitonesInOrder() {
        #expect(NoteName.allCases.map(\.semitonesFromC) == Array(0...11))
        #expect(NoteName.allCases.map(\.displayName) == ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])
    }
}

struct InputModeCopyTests {
    @Test func titlesMatchTheWelcomeButtonsTheFrameWalkerTaps() {
        #expect(InputMode.instrument.title == "I'm playing an instrument")
        #expect(InputMode.tapping.title == "I'll tap the fretboard")
    }

    @Test func shortTitlesHeadTheAchievementColumns() {
        #expect(InputMode.instrument.shortTitle == "Playing")
        #expect(InputMode.tapping.shortTitle == "Tapping")
    }

    @Test func everyModeHasItsOwnIcon() {
        let icons = InputMode.allCases.map(\.systemImage)
        #expect(icons.allSatisfy { !$0.isEmpty })
        #expect(Set(icons).count == InputMode.allCases.count)
    }
}

struct AppTabIdentityTests {
    @Test func everyTabIsItsOwnIdentityWithATitleAndIcon() {
        #expect(AppTab.allCases.map(\.id) == AppTab.allCases)
        #expect(Set(AppTab.allCases.map(\.title)).count == AppTab.allCases.count)
        #expect(Set(AppTab.allCases.map(\.systemImage)).count == AppTab.allCases.count)
    }
}

struct RootStringTests {
    @Test func rootStringsMapToTheThreeLowestGuitarStrings() {
        #expect(RootString.allCases.map(\.stringNumber) == [6, 5, 4])
    }

    @Test func labelsNameTheOpenString() {
        #expect(RootString.allCases.map(\.label) == ["Low E", "A", "D"])
        for rootString in RootString.allCases {
            let openNote = Instruments.guitar.note(at: rootString.stringNumber, fret: 0)
            #expect(openNote.map { rootString.label.hasSuffix($0.name.displayName) } == true)
        }
    }

    @Test func rawValuesStayStableBecauseTheyArePersisted() {
        #expect(RootString.allCases.map(\.rawValue) == ["e6", "a5", "d4"])
    }
}

struct SubscriptionPlanTests {
    @Test func productIdentifiersMatchTheAppStoreProducts() {
        #expect(SubscriptionPlan.monthly.productIdentifier == "com.yannbaglinbunod.fretboardmastery.pro.monthly")
        #expect(SubscriptionPlan.yearly.productIdentifier == "com.yannbaglinbunod.fretboardmastery.pro.yearly")
    }

    @Test func titlesAndBillingPeriodsReadNaturally() {
        #expect(SubscriptionPlan.monthly.title == "Monthly")
        #expect(SubscriptionPlan.yearly.title == "Yearly")
        #expect(SubscriptionPlan.monthly.billingPeriod == "month")
        #expect(SubscriptionPlan.yearly.billingPeriod == "year")
    }

    @Test func anOfferIsIdentifiedByItsPlan() {
        let offer = SubscriptionOffer(plan: .yearly, displayPrice: "$19.99")
        #expect(offer.id == .yearly)
        #expect(SubscriptionPlan.yearly.id == .yearly)
    }
}

struct EngineQualityLookupTests {
    @Test func everyQualityIsFoundByItsOwnId() {
        for quality in EngineQualities.all {
            #expect(EngineQualities.byId(quality.id) == quality)
        }
    }

    @Test func qualityIdsAreUnique() {
        #expect(Set(EngineQualities.all.map(\.id)).count == EngineQualities.all.count)
    }

    @Test func anUnknownIdIsNeitherFoundNorDominantNorMinorSeventh() {
        #expect(EngineQualities.byId("sus2") == nil)
        #expect(!EngineQualities.isDominant("sus2"))
        #expect(!EngineQualities.isMinorSeventh("sus2"))
    }

    @Test func dominantLookupFollowsTheQuality() {
        #expect(EngineQualities.isDominant("7"))
        #expect(EngineQualities.isDominant("13"))
        #expect(!EngineQualities.isDominant("maj7"))
        #expect(!EngineQualities.isDominant("m7"))
    }

    @Test func minorSeventhLookupFollowsTheQuality() {
        #expect(EngineQualities.isMinorSeventh("m7"))
        #expect(EngineQualities.isMinorSeventh("m7b5"))
        #expect(!EngineQualities.isMinorSeventh("7"))
        #expect(!EngineQualities.isMinorSeventh("m6"))
    }

    @Test func everyFormulaStartsOnTheRootAndAscends() {
        for quality in EngineQualities.all {
            #expect(quality.formula.first == 0)
            #expect(quality.formula == quality.formula.sorted())
        }
    }
}

struct PitchEngineErrorTests {
    @Test func aMissingMicrophoneInputExplainsItself() {
        #expect(PitchEngineError.noMicrophoneInput.localizedDescription == "No microphone input is available.")
    }
}
