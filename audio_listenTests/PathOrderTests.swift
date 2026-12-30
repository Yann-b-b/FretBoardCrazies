import Foundation
import Testing
@testable import audio_listen

struct PathOrderTests {
    private static let listedGuitarNotes: [Int: String] = [
        1: "E A D G B E", 2: "F G A", 3: "B C D", 5: "B C D E", 6: "E F G A",
        9: "E F G A B C D E", 10: "F# G# A# A# C# D#", 11: "C# D# F# G#",
        13: "E F G", 14: "A B C", 16: "A B C D", 17: "D E F G", 19: "B C D E", 20: "F G A B",
        22: "D# F# G# A# C# G# A# C# D# F#", 23: "C# D# F# G# A# F# G# A# C# D#"
    ]
    private static let listedBassNotes: [Int: String] = [
        1: "E A D G", 2: "F G A", 3: "B C D", 5: "E F G", 6: "A B C", 9: "B C D E", 10: "E F G A",
        13: "F# G# A# A# C# D#", 14: "C# D# F# G#", 16: "A B C D", 17: "D E F G",
        20: "D# F# G# G# A# C#", 21: "A# C# D# F#"
    ]
    private static let listedUkuleleNotes: [Int: String] = [
        1: "G C E A", 2: "D E F", 3: "F G A", 5: "B C D", 7: "A B C", 10: "E F G A", 11: "B C D E",
        14: "A# C# D# F# G#", 15: "F# G# A# C# D#", 17: "G A B C", 18: "D E F G",
        22: "C# D# F# G# A#", 23: "G# A# C# D# F#"
    ]
    private static let listedBanjoNotes: [Int: String] = [
        1: "G D G B D", 2: "A B C", 3: "E F G", 5: "D E F G", 6: "A B C D", 9: "E F G", 10: "C D E",
        12: "A B C D", 13: "F G A B", 16: "A B C D",
        18: "G# A# C# D# F# D# F# G# A# C#", 19: "D# F# G# A# C# C# D# F# G# A#", 20: "G# A# C#"
    ]
    private static let listedMandolinNotes: [Int: String] = [
        1: "G D A E", 2: "A B C D", 3: "E F G A", 5: "E F G", 6: "B C D",
        9: "G# A# C# D# F# G#", 10: "D# F# A# C#", 12: "B C D E", 13: "F G A B", 15: "F G A", 16: "C D E",
        20: "A# C# D# F# G# A#", 21: "F# G# C# D#"
    ]
    private static let listedNotes: [String: [Int: String]] = [
        "guitar": listedGuitarNotes, "bass": listedBassNotes, "ukulele": listedUkuleleNotes,
        "banjo": listedBanjoNotes, "mandolin": listedMandolinNotes
    ]
    private static let bossNumbers: [String: [Int]] = [
        "guitar": [4, 7, 8, 12, 15, 18, 21, 24],
        "bass": [4, 7, 8, 11, 12, 15, 18, 19, 22, 23],
        "ukulele": [4, 6, 8, 9, 12, 13, 16, 19, 20, 21, 24, 25],
        "banjo": [4, 7, 8, 11, 14, 15, 17, 21, 22, 23, 24],
        "mandolin": [4, 7, 8, 11, 14, 17, 18, 19, 22, 23]
    ]
    private static let longestWhyNowOnOneLine = 64
    private static let lettersAWhyItMattersMayRunPastTheLongestGuitarOne = 10

    private func instrument(_ id: String) throws -> Instrument {
        try #require(Instruments.all.first { $0.id == id })
    }

    private func names(at positions: [FretPosition], on instrument: Instrument) -> String {
        positions.compactMap { instrument.note(at: $0.string, fret: $0.fret)?.name.displayName }.joined(separator: " ")
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyListedPositionSoundsTheNoteTheResearchLists(instrumentID: String) throws {
        let instrument = try instrument(instrumentID)
        let stages = GuidedPath.stages(for: instrument)
        let plans = PathOrders.plans(for: instrument)
        let listed = try #require(Self.listedNotes[instrumentID])
        #expect(stages.filter { $0.kind == .boss }.map(\.number) == Self.bossNumbers[instrumentID])
        #expect(Set(listed.keys) == Set(stages.filter { $0.kind == .region }.map(\.number)))
        for (plan, stage) in zip(plans, stages) where stage.kind == .region {
            #expect(names(at: plan.positions, on: instrument) == listed[stage.number], "\(instrumentID) stage \(stage.number)")
        }
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyInstrumentIsTaughtEveryDrillNoteAndEndsOnOneNoteOnEveryString(instrumentID: String) throws {
        let instrument = try instrument(instrumentID)
        let universe = Set(instrument.drillUniverse)
        let stages = GuidedPath.stages(for: instrument)
        #expect(stages.map(\.index) == Array(stages.indices))
        #expect(Set(stages.filter { $0.kind == .region }.flatMap(\.items)) == universe)
        for stage in stages {
            #expect(stage.items.count >= 3, "\(instrumentID) stage \(stage.number)")
            #expect(Set(stage.items).count == stage.items.count)
            #expect(Set(stage.items).isSubset(of: universe))
            #expect(Set(stage.strings) == Set(stage.items.map(\.string)))
            #expect(Set(stage.positions.map { DrillItemKey(noteName: instrument.note(at: $0.string, fret: $0.fret)?.name ?? .c, string: $0.string) }) == Set(stage.items))
            #expect(stage.positions.allSatisfy { $0.fret <= PathNeck.lastFret })
        }
        let finalBoss = try #require(stages.last)
        #expect(finalBoss.kind == .boss)
        #expect(finalBoss.asksInOrder)
        #expect(Set(finalBoss.items) == universe)
        #expect(finalBoss.items.count == universe.count)
        #expect(finalBoss.positions.allSatisfy { $0.fret <= GameTargetFretBounds.limitedMaxFretInclusive })
        #expect(finalBoss.items.map(\.noteName).reduce(into: [NoteName]()) { if $0.last != $1 { $0.append($1) } } == PathNeck.fourthsOrder)
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyBossHoldsOnlyNotesThatAnEarlierStageTaught(instrumentID: String) throws {
        let stages = GuidedPath.stages(for: try instrument(instrumentID))
        var taught = Set<DrillItemKey>()
        for stage in stages {
            switch stage.kind {
            case .region: taught.formUnion(stage.items)
            case .boss: #expect(Set(stage.items).isSubset(of: taught), "\(instrumentID) stage \(stage.number)")
            }
        }
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyStageSaysWhyItComesNowOnOneLine(instrumentID: String) throws {
        let stages = GuidedPath.stages(for: try instrument(instrumentID))
        for stage in stages {
            let reason = try #require(stage.reason)
            for style in NotationStyle.allCases {
                let whyNow = PathStageText.display(reason.whyNow, style: style)
                #expect(!whyNow.isEmpty)
                #expect(whyNow.count <= Self.longestWhyNowOnOneLine, "\(instrumentID) stage \(stage.number): \(whyNow.count)")
                #expect(!whyNow.contains("{") && !whyNow.contains("}"))
            }
            #expect(stage.kind == .region || stage.label != nil)
        }
        #expect(stages.contains { $0.reason?.goodTimeToLearn != nil })
    }

    @Test(arguments: Instruments.all.map(\.id))
    func everyStageSaysWhyItMattersAtTheLengthOfAGuitarCard(instrumentID: String) throws {
        let stages = GuidedPath.stages(for: try instrument(instrumentID))
        for style in NotationStyle.allCases {
            let guitarCardLengths = GuidedPath.stages(for: Instruments.guitar)
                .compactMap { $0.reason?.whyItMatters }
                .map { PathStageText.display($0, style: style).count }
            let longestGuitarCard = try #require(guitarCardLengths.max())
            for stage in stages {
                let reason = try #require(stage.reason)
                #expect(reason.hasMoreToRead)
                let whyItMatters = PathStageText.display(try #require(reason.whyItMatters), style: style)
                #expect(!whyItMatters.isEmpty)
                #expect(
                    whyItMatters.count <= longestGuitarCard + Self.lettersAWhyItMattersMayRunPastTheLongestGuitarOne,
                    "\(instrumentID) stage \(stage.number): \(whyItMatters.count)"
                )
                for shown in [whyItMatters, PathStageText.display(reason.goodTimeToLearn ?? "", style: style)] {
                    #expect(!shown.contains("{") && !shown.contains("}") && !shown.contains("—"), "\(instrumentID) stage \(stage.number)")
                }
            }
        }
    }

    @Test func theGuitarOrderLinksTheRootStringsThenTheOctaveStringsThenStringTwo() throws {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        #expect(stages.count == 24)
        #expect(stages.allSatisfy { $0.reason?.whyItMatters != nil })
        #expect(stages[0].label == "Open strings")
        #expect(stages[0].positions.allSatisfy { $0.fret == 0 })
        #expect(stages[1].strings == [6])
        #expect(stages[1].positions == [1, 3, 5].map { FretPosition(string: 6, fret: $0) })
        #expect(stages[2].strings == [5])
        #expect(stages[2].positions == [2, 3, 5].map { FretPosition(string: 5, fret: $0) })
        #expect(stages[3].kind == .boss)
        #expect(stages[3].strings == [6, 5])
        #expect(Set(stages[3].items) == Set(stages[1].items + stages[2].items + stages[0].items.filter { $0.string >= 5 }))
        #expect(stages[4].items.map(\.noteName) == [.b, .c, .d, .e])
        #expect(stages[5].items.map(\.noteName) == [.e, .f, .g, .a])
        #expect(stages[6].kind == .boss)
        #expect(stages[6].items.count == 8)
        #expect(stages[7].strings == [6, 5])
        #expect(stages[7].items.count == 14)
        #expect(stages[8].strings == [1])
        #expect(stages[11].items.count == 24)
        #expect(stages[12].strings == [4])
        #expect(stages[13].strings == [3])
        #expect(stages[14].kind == .boss)
        #expect(stages[14].strings == [4, 3])
        #expect(stages[17].strings == [4, 3])
        #expect(stages[18].reason?.whyNow.contains("one fret lower") == true)
        #expect(stages[20].items.count == 42)
        #expect(stages[20].items.allSatisfy { $0.noteName.isNatural })
        #expect(stages[21].strings == [4, 3])
        #expect(stages[22].strings == [2, 1])
        let finalBoss = stages[23]
        #expect(Array(finalBoss.items.prefix(7)) == [6, 5, 4, 3, 2, 1].map { DrillItemKey(noteName: .c, string: $0) } + [DrillItemKey(noteName: .f, string: 6)])
        #expect(stages.filter(\.asksInOrder) == [finalBoss])
    }

    @Test func theBanjoShortStringKeepsItsOwnFretsAndIsNeverAskedForANoteItLacks() {
        let banjo = Instruments.banjo
        let stages = GuidedPath.stages(for: banjo)
        let shortString = 5
        #expect(stages[0].positions.first == FretPosition(string: shortString, fret: Instruments.banjoDroneStartFret))
        #expect(stages[15].strings == [shortString])
        #expect(stages[15].items.map(\.noteName) == [.a, .b, .c])
        #expect(stages[19].strings == [shortString])
        #expect(stages.flatMap(\.positions).filter { $0.string == shortString }.allSatisfy {
            (Instruments.banjoDroneStartFret...GameTargetFretBounds.limitedMaxFretInclusive).contains($0.fret)
        })
        #expect(stages[21].items.map(\.noteName).filter { $0 == .g }.count == 3)
        #expect(Set(stages[21].items.map(\.noteName)) == [.g, .c, .d])
        #expect(Set(stages[22].items.map(\.noteName)) == [.a, .e, .f, .b])
        #expect(Set(stages[22].strings) == [3, 1, 2])
    }

    @Test(arguments: ["guitar", "bass", "ukulele", "banjo"])
    func aRetunedInstrumentKeepsEveryStageAtItsPositionsAndNamesThemByItsTuning(instrumentID: String) throws {
        let family = try instrument(instrumentID)
        let standard = GuidedPath.stages(for: family)
        for tuning in Tunings.common(for: family) where !tuning.isStandard {
            let retuned = family.retuned(to: tuning)
            let stages = GuidedPath.stages(for: retuned)
            #expect(stages.map(\.id) == standard.map(\.id))
            #expect(stages.map(\.positions) == standard.map(\.positions))
            #expect(stages.map(\.kind) == standard.map(\.kind))
            #expect(Set(stages.filter { $0.kind == .region }.flatMap(\.items)) == Set(retuned.drillUniverse))
            #expect(stages.allSatisfy { $0.reason == nil })
            #expect(stages.allSatisfy { $0.kind == .region || $0.label == nil })
            #expect(stages[0].label == standard[0].label)
            for stage in stages {
                #expect(stage.items.allSatisfy { item in
                    stage.positions.contains { retuned.note(at: $0.string, fret: $0.fret)?.name == item.noteName && $0.string == item.string }
                })
            }
        }
    }

    @Test func dropDNamesTheLowStringsStagesFromD() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id == "drop-d" })
        let stages = GuidedPath.stages(for: Instruments.guitar.retuned(to: dropD))
        #expect(stages[0].items.first == DrillItemKey(noteName: .d, string: 6))
        #expect(stages[1].items.map(\.noteName) == [.dSharp, .f, .g])
        #expect(stages[2].items.map(\.noteName) == [.b, .c, .d])
    }

    @Test(arguments: Instruments.all.map(\.id))
    func noNewStageSharesAnIdentityWithAStageOfTheOrderBefore(instrumentID: String) throws {
        let highestIDOfTheOrderBefore = 399
        let stages = GuidedPath.stages(for: try instrument(instrumentID))
        #expect(Set(stages.map(\.id)).count == stages.count)
        #expect(stages.allSatisfy { $0.id > highestIDOfTheOrderBefore })
        #expect(stages.map(\.id) == stages.map { PathStageIdentity.id(ofLinkedStringsStage: $0.number) })
    }

    @Test func sprintBestsSavedUnderTheOrderBeforeAreLeftBehindAndLearnedNotesStillCount() throws {
        let suiteName = "PathOrderTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let guitar = Instruments.guitar
        let idsOfTheOrderBefore = [6, 5, 4, 50, 51, 106, 151, 206, 250, 350]
        for id in idsOfTheOrderBefore {
            defaults.set(TouchSprint.passScore, forKey: SprintBestStore.userDefaultsKey(forStage: id, medium: .touch, instrument: guitar))
        }
        let builder = PathProgressBuilder(sprintBests: SprintBestStore(defaults: defaults))
        let fresh = builder.progress(for: guitar, stats: [:])
        #expect(fresh.completedCount == 0)
        #expect(fresh.stages.allSatisfy { fresh.sprintBest(of: $0) == 0 })
        #expect(fresh.currentStage == fresh.stages[0])

        let learnedNote = ItemStats(box: PathProgress.learnedBox, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))
        let lowStrings = guitar.drillUniverse.filter { $0.string >= 5 && $0.noteName.isNatural }
        let returning = builder.progress(for: guitar, stats: Dictionary(uniqueKeysWithValues: lowStrings.map { ($0, learnedNote) }))
        #expect(returning.stages[1...7].allSatisfy { returning.isComplete($0) })
        #expect(returning.currentStage == returning.stages[0])
        #expect(returning.furthestStage == returning.stages[8])

        #expect(SprintBestStore(defaults: defaults).record(score: 12, forStage: fresh.stages[0].id, instrument: guitar))
        #expect(builder.progress(for: guitar, stats: [:]).sprintBest(of: fresh.stages[0]) == 12)
    }

    @Test func noteNamesInAReasonFollowTheNotationStyle() {
        let written = "{E} to {F} is one fret; {Bb} and {C#} name the Bb and C#m chords."
        #expect(PathStageText.display(written, style: .letters) == "E to F is one fret; Bb and C# name the Bb and C#m chords.")
        #expect(PathStageText.display(written, style: .solfege) == "mi to fa is one fret; sib and do# name the Bb and C#m chords.")
        #expect(PathStageText.display("No notes here.", style: .solfege) == "No notes here.")
        #expect(PathStageText.display("An unclosed {E stays as written", style: .letters) == "An unclosed {E stays as written")
        #expect(PathStageText.display("{X} is no note", style: .letters) == "X is no note")
        #expect(PathStageText.sentence("{B} to {C} is one fret.", style: .solfege) == "Si to do is one fret.")
        #expect(PathStageText.sentence("", style: .solfege) == "")
    }

    @Test func aPromptSequenceAsksItsItemsInOrderAndStartsAgain() {
        let items = [DrillItemKey(noteName: .c, string: 6), DrillItemKey(noteName: .c, string: 5), DrillItemKey(noteName: .f, string: 6)]
        var sequence = PromptSequence(items: items)
        #expect((0..<7).map { _ in sequence.next() } == items + items + [items[0]])
        var empty = PromptSequence(items: [])
        #expect(empty.next() == nil)
    }

    @Test func aSequencePromptAsksForTheItemAtItsLowestFretInRange() throws {
        let select = SelectNextPromptUseCase(instrument: Instruments.guitar)
        let prompt = try #require(select.prompt(toFind: DrillItemKey(noteName: .c, string: 5), frets: FretRange.firstTwelve.frets))
        #expect(prompt.direction == .findPosition)
        #expect(prompt.string == 5)
        #expect(prompt.targetNote == Instruments.guitar.note(at: 5, fret: 3))
        #expect(prompt.itemKey == DrillItemKey(noteName: .c, string: 5))
        let openE = try #require(select.prompt(toFind: DrillItemKey(noteName: .e, string: 6), frets: FretRange.firstTwelve.frets))
        #expect(openE.targetNote == Instruments.guitar.note(at: 6, fret: 0))
        #expect(select.prompt(toFind: DrillItemKey(noteName: .c, string: 5), frets: 0...2) == nil)
        #expect(SelectNextPromptUseCase(instrument: Instruments.banjo).prompt(toFind: DrillItemKey(noteName: .d, string: 5), frets: FretRange.firstTwelve.frets) == nil)
    }
}

struct LockedStageTextTests {
    private let stages = GuidedPath.stages(for: Instruments.guitar)

    private var naming: PathStageNaming {
        PathStageNaming(instrument: Instruments.guitar, style: .letters, lastStageIndex: stages.count - 1)
    }

    @Test func aLockedStageNamesTheStageJustBeforeIt() {
        #expect(naming.whatOpens(stages[2]) == "Opens when stage 2 is finished.")
    }

    @Test func theFinalBossWaitsOnTheStageBeforeItNotOnThePlayersPlace() throws {
        let finalBoss = try #require(stages.last)
        #expect(naming.whatOpens(finalBoss) == "Opens when stage \(stages.count - 1) is finished.")
    }

    @Test func theFirstStageWaitsOnNothing() {
        #expect(naming.whatOpens(stages[0]) == "Open from the start.")
    }
}
