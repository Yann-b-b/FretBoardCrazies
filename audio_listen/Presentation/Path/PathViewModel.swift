import Combine
import Foundation

final class PathViewModel: ObservableObject {
    let instrument: Instrument

    @Published private(set) var stats: [DrillItemKey: ItemStats]
    @Published private(set) var progress: PathProgress
    @Published private(set) var selectedStageIndex: Int
    @Published private(set) var stageWhoseReasonIsOnShow: PathStage?

    private let progressRepository: DrillProgressRepositoryProtocol
    private let progressBuilder: PathProgressBuilder
    private let lessons: PathLessonKeeping
    private let makeSprintProgress: (Int, SprintMedium) -> SprintProgress

    init(
        instrument: Instrument,
        progressRepository: DrillProgressRepositoryProtocol,
        progressBuilder: PathProgressBuilder,
        lessons: PathLessonKeeping,
        makeSprintProgress: @escaping (Int, SprintMedium) -> SprintProgress
    ) {
        self.instrument = instrument
        self.progressRepository = progressRepository
        self.progressBuilder = progressBuilder
        self.lessons = lessons
        self.makeSprintProgress = makeSprintProgress
        let stats = progressRepository.loadAll(for: instrument)
        let progress = progressBuilder.progress(for: instrument, stats: stats)
        self.stats = stats
        self.progress = progress
        selectedStageIndex = Self.restingStageIndex(in: progress)
        showReasonIfUnread()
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
        selectedStageIndex = Self.restingStageIndex(in: progress)
        stageWhoseReasonIsOnShow = nil
        showReasonIfUnread()
    }

    func select(_ stage: PathStage) {
        selectedStageIndex = stage.index
        stageWhoseReasonIsOnShow = nil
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
        let passes = progress.status(of: stage) == .locked ? "\(medium.passScore) right passes this stage early" : "\(medium.passScore) right passes"
        let seconds = Int(SprintRun.seconds)
        let review = SprintReview.reviewItems(for: stage, in: stages, stats: stats)
        let notes = review.isEmpty
            ? "its \(stage.items.count) notes"
            : "its \(stage.items.count) notes and \(review.count) from earlier stages"
        let detail = stage.asksInOrder
            ? "Stage \(stage.number) sprint: \(seconds) seconds, one note on each string in turn. \(passes)."
            : "Stage \(stage.number) sprint: \(seconds) seconds on \(notes). \(passes), and a miss costs only time."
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
        guard let stage = progress.currentStage, stage.index == selectedStageIndex, stage.reason?.hasMoreToRead == true else { return }
        if !lessons.seenIDs().contains(reasonSeenID(of: stage)) {
            stageWhoseReasonIsOnShow = stage
        }
    }
}
