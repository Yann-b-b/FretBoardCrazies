import Combine
import Foundation

final class PathViewModel: ObservableObject {
    let instrument: Instrument

    @Published private(set) var stats: [DrillItemKey: ItemStats]
    @Published private(set) var progress: PathProgress
    @Published private(set) var bonus: PathBonusProgress
    @Published private(set) var selectedStageIndex: Int
    @Published private(set) var selectedBonusStop: PathBonusStop?
    @Published private(set) var stageWhoseReasonIsOnShow: PathStage?

    private let progressRepository: DrillProgressRepositoryProtocol
    private let progressBuilder: PathProgressBuilder
    private let bonusProgressBuilder: PathBonusProgressBuilder
    private let lessons: PathLessonKeeping
    private let lookedAtMemory: PathLookedAtMemory
    private let makeSprintProgress: (Int, SprintMedium) -> SprintProgress

    init(
        instrument: Instrument,
        progressRepository: DrillProgressRepositoryProtocol,
        progressBuilder: PathProgressBuilder,
        bonusProgressBuilder: PathBonusProgressBuilder,
        lessons: PathLessonKeeping,
        lookedAtMemory: PathLookedAtMemory,
        makeSprintProgress: @escaping (Int, SprintMedium) -> SprintProgress
    ) {
        self.instrument = instrument
        self.progressRepository = progressRepository
        self.progressBuilder = progressBuilder
        self.bonusProgressBuilder = bonusProgressBuilder
        self.lessons = lessons
        self.lookedAtMemory = lookedAtMemory
        self.makeSprintProgress = makeSprintProgress
        let stats = progressRepository.loadAll(for: instrument)
        let progress = progressBuilder.progress(for: instrument, stats: stats)
        self.stats = stats
        self.progress = progress
        let bonus = bonusProgressBuilder.progress(for: instrument, stages: progress.stages)
        self.bonus = bonus
        selectedStageIndex = Self.restingStageIndex(in: progress)
        lookAgainAtWhatWasLookedAt()
        showReasonIfUnread()
    }

    private func lookAgainAtWhatWasLookedAt() {
        selectedStageIndex = Self.restingStageIndex(in: progress)
        selectedBonusStop = nil
        guard let lookedAt = lookedAtMemory.lookedAt else { return }
        guard lookedAt.instrumentID == instrument.id,
              lookedAt.currentStageIndexWhenChosen == progress.currentStage?.index,
              stages.indices.contains(lookedAt.stageIndex) else {
            lookedAtMemory.lookedAt = nil
            return
        }
        selectedStageIndex = lookedAt.stageIndex
        selectedBonusStop = lookedAt.bonusStopID.flatMap { id in bonus.stops.first { $0.id == id } }
    }

    private func rememberWhatIsLookedAt() {
        lookedAtMemory.lookedAt = PathLookedAt(
            instrumentID: instrument.id,
            currentStageIndexWhenChosen: progress.currentStage?.index,
            stageIndex: selectedStageIndex,
            bonusStopID: selectedBonusStop?.id
        )
    }

    private static func restingStageIndex(in progress: PathProgress) -> Int {
        progress.currentStage?.index ?? max(progress.stages.count - 1, 0)
    }

    var stages: [PathStage] { progress.stages }

    var selectedStage: PathStage? {
        stages.indices.contains(selectedStageIndex) ? stages[selectedStageIndex] : nil
    }

    func reload() {
        stats = progressRepository.loadAll(for: instrument)
        progress = progressBuilder.progress(for: instrument, stats: stats)
        bonus = bonusProgressBuilder.progress(for: instrument, stages: progress.stages)
        lookAgainAtWhatWasLookedAt()
        stageWhoseReasonIsOnShow = nil
        showReasonIfUnread()
    }

    func select(_ stage: PathStage) {
        selectedStageIndex = stage.index
        selectedBonusStop = nil
        stageWhoseReasonIsOnShow = nil
        rememberWhatIsLookedAt()
    }

    func select(_ bonusStop: PathBonusStop) {
        selectedStageIndex = bonusStop.boss.index
        selectedBonusStop = bonusStop
        stageWhoseReasonIsOnShow = nil
        rememberWhatIsLookedAt()
    }

    func isOpen(_ bonusStop: PathBonusStop) -> Bool {
        progress.isComplete(bonusStop.boss)
    }

    func bonusRun(for bonusStop: PathBonusStop, in mode: PathBonusMode, style: NotationStyle) -> PathBonusRun {
        PathBonusRun(stop: bonusStop, mode: mode, title: bonusStop.title, detail: Self.rules(of: bonusStop, in: mode, style: style))
    }

    static let mostNoteNamesSpeltOut = 5
    static let mostIntervalsSpeltOut = 2

    static func heardNotes(of pool: EarNotePool, style: NotationStyle) -> String {
        if pool.noteNames.count == NoteName.allCases.count { return "any of the twelve notes" }
        guard pool.noteNames.count <= mostNoteNamesSpeltOut else { return "one of \(pool.noteNames.count) notes" }
        return pool.noteNames.map { $0.displayName(style: style) }.formatted(.list(type: .or))
    }

    static func rules(of bonusStop: PathBonusStop, in mode: PathBonusMode, style: NotationStyle) -> String {
        switch bonusStop.kind {
        case .byEar(let pool):
            let answer = mode == .earBySaying ? "say" : "pick"
            let scores = BonusStars.rightFirstTimeForEachStar.map(String.init).formatted(.list(type: .and))
            return "Hear \(heardNotes(of: pool, style: style)), then \(answer) its name. \(scores) of \(BonusStars.quizQuestionCount) right first time earn the stars."
        case .findThemAll(let noteNames):
            let seconds = Int(BonusStars.secondsAllowedForThreeStars(noteCount: noteNames.count))
            return "Tap every place of \(noteNames.count) notes, one note at a time. Stars for finishing, for \(BonusStars.mostWrongTapsForTwoStars) wrong taps or fewer, and for none inside \(seconds) seconds."
        case .intervals(let pool):
            let scores = BonusStars.rightFirstTimeForEachStar.map(String.init).formatted(.list(type: .and))
            let asked = pool.intervals.count <= mostIntervalsSpeltOut
                ? "the " + pool.intervals.map(\.name).formatted(.list(type: .or))
                : "one of \(pool.intervals.count) intervals"
            return "A note is shown; tap \(asked) above it. \(scores) of \(BonusStars.quizQuestionCount) right first time earn the stars."
        }
    }

    static func purpose(of bonusStop: PathBonusStop) -> String {
        switch bonusStop.kind {
        case .byEar: "Name notes by sound, starting from the open strings and adding a few at each stop."
        case .findThemAll: "Every place of one note, on every string: the neck as one map."
        case .intervals: "The distance between two notes is a shape that works anywhere on the neck."
        }
    }

    func showReason(for stage: PathStage) {
        guard stage.reason?.hasMoreToRead == true else { return }
        stageWhoseReasonIsOnShow = stage
    }

    func dismissReason() {
        guard let stage = stageWhoseReasonIsOnShow else { return }
        lessons.markSeen(reasonSeenID(of: stage))
        stageWhoseReasonIsOnShow = nil
    }

    func sprintDrill(for stage: PathStage, in medium: SprintMedium) -> FocusedDrill {
        let passes = progress.status(of: stage) == .locked ? "\(medium.passScore) \(medium.answersThatScore) passes it early" : "\(medium.passScore) \(medium.answersThatScore) passes"
        let seconds = Int(SprintRun.seconds)
        let review = SprintReview.reviewItems(for: stage, in: stages, stats: stats)
        let notes = review.isEmpty
            ? "its \(stage.items.count) notes"
            : "its \(stage.items.count) notes plus \(review.count) earlier"
        let detail = stage.asksInOrder
            ? "Stage \(stage.number) sprint: \(seconds) seconds, one note per string in turn. \(passes)."
            : "Stage \(stage.number) sprint: \(seconds) seconds on \(notes). \(passes)."
        return FocusedDrill(
            origin: .path,
            title: "\(medium.title) sprint",
            detail: detail,
            items: stage.items + review,
            sprint: makeSprintProgress(stage.id, medium),
            asksInOrder: stage.asksInOrder
        )
    }

    func stageFreePlayDrill(for stage: PathStage) -> FocusedDrill {
        FocusedDrill(
            origin: .path,
            title: "Stage \(stage.number) free play",
            detail: "The \(stage.items.count) notes of stage \(stage.number), untimed, for as long as you like. Only these are asked.",
            items: stage.items,
            sprint: nil
        )
    }

    func unlockedNotesDrill() -> FocusedDrill {
        let unlocked = progress.unlockedItems
        return FocusedDrill(
            origin: .path,
            title: "Unlocked notes",
            detail: "The \(unlocked.count) notes of your finished Path stages. Only these are asked.",
            items: unlocked,
            sprint: nil
        )
    }

    private func reasonSeenID(of stage: PathStage) -> String {
        PathStageReason.seenID(ofStage: stage.id, instrumentFamilyID: instrument.familyID)
    }

    private func showReasonIfUnread() {
        guard selectedBonusStop == nil else { return }
        guard let stage = progress.currentStage, stage.index == selectedStageIndex, stage.reason?.hasMoreToRead == true else { return }
        if !lessons.seenIDs().contains(reasonSeenID(of: stage)) {
            stageWhoseReasonIsOnShow = stage
        }
    }
}
