import CoreGraphics
import Foundation
import Testing
@testable import audio_listen

struct NeckMapTests {
    private static let size = CGSize(width: 600, height: 138)
    private let learnedNote = ItemStats(box: PathProgress.learnedBox, attempts: 4, correct: 3, lastReactionTime: 1.2, lastSeenAt: Date(timeIntervalSince1970: 1_700_000_000))

    private func layout(_ instrument: Instrument, _ handedness: Handedness = .right) -> NeckMapLayout {
        NeckMapLayout(instrument: instrument, stages: GuidedPath.stages(for: instrument), handedness: handedness, size: Self.size)
    }

    private func progress(learning learned: [PathStage] = [], sprintBests: [Int: Int] = [:]) -> PathProgress {
        let stats = Dictionary(uniqueKeysWithValues: Set(learned.flatMap(\.items)).map { ($0, learnedNote) })
        return PathProgress(stages: GuidedPath.stages(for: Instruments.guitar), stats: stats, touchSprintBests: sprintBests)
    }

    @Test(arguments: Instruments.all)
    func everyFretUpToTheTwelfthHasOneCellOwnedByTheStageThatIntroducesIt(instrument: Instrument) {
        let layout = layout(instrument)
        #expect(Set(layout.cells.map(\.position)).count == layout.cells.count)
        #expect(Set(layout.cells.map(\.item)) == Set(instrument.drillUniverse))
        for cell in layout.cells {
            let owner = layout.stages[cell.stageIndex]
            #expect(owner.kind == .region)
            #expect(owner.items.contains(cell.item))
            #expect(instrument.note(at: cell.position.string, fret: cell.position.fret)?.name == cell.item.noteName)
            #expect(CGRect(origin: .zero, size: layout.boardSize).insetBy(dx: -0.001, dy: -0.001).contains(layout.frame(of: cell)))
        }
        for stage in layout.stages {
            #expect(Set(layout.cells(of: stage).map(\.position)) == Set(stage.positions))
            #expect(!layout.outlines(of: stage).isEmpty)
        }
        for stage in layout.stages where stage.kind == .region {
            #expect(layout.anchor(of: stage) != nil)
        }
        #expect(layout.bosses == layout.stages.filter { $0.kind == .boss })
    }

    @Test func theTwelfthFretBelongsToTheStageThatReachesItAndTheOpenStringToTheFirst() throws {
        let layout = layout(Instruments.guitar)
        let open = try #require(layout.cells.first { $0.position == FretPosition(string: 6, fret: 0) })
        let twelfth = try #require(layout.cells.first { $0.position == FretPosition(string: 6, fret: 12) })
        #expect(open.item == twelfth.item)
        #expect(open.stageIndex == 0)
        #expect(twelfth.stageIndex == 4)
        #expect(layout.cells.count == 6 * 13)
        #expect(self.layout(Instruments.banjo).cells.filter { $0.position.string == 5 }.map(\.position.fret) == Array(5...11))
    }

    @Test func aStageIsOutlinedAsItsRunsOfNeighbouringFrets() throws {
        let layout = layout(Instruments.guitar)
        let lowFGA = layout.outlines(of: layout.stages[1])
        #expect(lowFGA.count == 3)
        #expect(lowFGA.allSatisfy { abs($0.height - layout.rowHeight) < 0.001 })
        #expect(lowFGA.map { ($0.width / layout.cellWidth).rounded() } == [1, 1, 1])
        let sharpsOnBothRootStrings = layout.outlines(of: layout.stages[10])
        #expect(sharpsOnBothRootStrings.count == 2)
        #expect(sharpsOnBothRootStrings.allSatisfy { abs($0.height - 2 * layout.rowHeight) < 0.001 })
        let openStrings = layout.outlines(of: layout.stages[0])
        #expect(openStrings.count == 1)
        #expect(abs((openStrings.first?.height ?? 0) - 6 * layout.rowHeight) < 0.001)
        let finalBoss = try #require(layout.stages.last)
        let wholeNeck = layout.outlines(of: finalBoss)
        #expect(wholeNeck.count == 1)
        #expect(abs((wholeNeck.first?.width ?? 0) - 12 * layout.cellWidth) < 0.001)
        #expect(layout.outlines(of: layout.stages[21]).count == 6)
    }

    @Test(arguments: Instruments.all)
    func aLeftHandedNeckIsTheMirrorImage(instrument: Instrument) {
        let right = layout(instrument, .right)
        let left = layout(instrument, .left)
        #expect(right.cells == left.cells)
        for cell in right.cells {
            #expect(abs(left.frame(of: cell).midX - (right.boardSize.width - right.frame(of: cell).midX)) < 0.001)
            #expect(abs(left.frame(of: cell).midY - right.frame(of: cell).midY) < 0.001)
        }
        for stage in right.stages {
            let mirrored = right.outlines(of: stage).map { right.boardSize.width - $0.maxX }.sorted()
            #expect(zip(mirrored, left.outlines(of: stage).map(\.minX).sorted()).allSatisfy { abs($0 - $1) < 0.001 })
        }
    }

    @Test func aRetunedNeckNamesItsCellsByItsTuning() throws {
        let dropD = try #require(Tunings.common(for: Instruments.guitar).first { $0.id == "drop-d" })
        let layout = layout(Instruments.guitar.retuned(to: dropD))
        let openLowString = try #require(layout.cells.first { $0.position == FretPosition(string: 6, fret: 0) })
        #expect(openLowString.item.noteName == .d)
        #expect(layout.cells.count == 6 * 13)
    }

    @Test func theBoardLeavesRoomForTheBossTabs() {
        let layout = layout(Instruments.guitar)
        #expect(abs(layout.boardSize.width - (Self.size.width - NeckMapLayout.bossesWidth - NeckMapLayout.sectionGap)) < 0.001)
        #expect(layout.boardSize.height == Self.size.height)
        let mostBosses = Instruments.all.map { GuidedPath.stages(for: $0).filter { $0.kind == .boss }.count }.max() ?? 0
        let rows = CGFloat((mostBosses + NeckMapLayout.bossColumns - 1) / NeckMapLayout.bossColumns)
        #expect(NeckMapLayout.bossHeadingHeight + rows * (NeckMapLayout.bossTabHeight + NeckMapLayout.bossTabGap) <= Self.size.height)
    }

    @Test func aNewPlayersNeckIsFoggedPastTheFirstStage() {
        let progress = progress()
        #expect(progress.neckState(of: progress.stages[0]) == .open)
        #expect(progress.stages.dropFirst().allSatisfy { progress.neckState(of: $0) == .fogged })
    }

    @Test func aStageFinishedByLearningOrBySprintIsLitAndTheNextIsOpen() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let learned = progress(learning: [stages[0]])
        #expect(learned.neckState(of: stages[0]) == .lit)
        #expect(learned.neckState(of: stages[1]) == .open)
        #expect(learned.neckState(of: stages[2]) == .fogged)
        let sprinted = progress(sprintBests: [stages[0].id: TouchSprint.passScore])
        #expect(sprinted.neckState(of: stages[0]) == .lit)
        #expect(sprinted.neckState(of: stages[1]) == .open)
        let aheadInFreePractice = progress(learning: [stages[5]])
        #expect(aheadInFreePractice.neckState(of: stages[5]) == .lit)
        #expect(aheadInFreePractice.neckState(of: stages[6]) == .open)
        #expect(aheadInFreePractice.neckState(of: stages[7]) == .fogged)
    }

    @Test func aBossPassedBySprintClearsTheFogFromTheStagesItHolds() {
        let stages = GuidedPath.stages(for: Instruments.guitar)
        let firstBoss = stages[3]
        let progress = progress(sprintBests: [firstBoss.id: TouchSprint.passScore])
        #expect(progress.neckState(of: firstBoss) == .lit)
        #expect(firstBoss.kind == .boss)
        #expect(stages[1...2].allSatisfy { progress.neckState(of: $0) == .open })
        #expect(progress.neckState(of: stages[6]) == .fogged)
    }
}
