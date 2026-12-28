import Combine
import Foundation

final class PathViewModel: ObservableObject {
    let instrument: Instrument

    @Published private(set) var stats: [DrillItemKey: ItemStats]
    @Published private(set) var progress: PathProgress
    @Published private(set) var selectedStageIndex: Int
    @Published private(set) var lessonOnShow: PathLesson?

    private let progressRepository: DrillProgressRepositoryProtocol
    private let progressBuilder: PathProgressBuilder
    private let lessons: PathLessonKeeping
    private let clock: Clock
    private let makeSessionProgress: () -> SessionProgress
    private let makeSprintProgress: (Int) -> SprintProgress

    init(
        instrument: Instrument,
        progressRepository: DrillProgressRepositoryProtocol,
        progressBuilder: PathProgressBuilder,
        lessons: PathLessonKeeping,
        clock: Clock,
        makeSessionProgress: @escaping () -> SessionProgress,
        makeSprintProgress: @escaping (Int) -> SprintProgress
    ) {
        self.instrument = instrument
        self.progressRepository = progressRepository
        self.progressBuilder = progressBuilder
        self.lessons = lessons
        self.clock = clock
        self.makeSessionProgress = makeSessionProgress
        self.makeSprintProgress = makeSprintProgress
        let stats = progressRepository.loadAll(for: instrument)
        let progress = progressBuilder.progress(for: instrument, stats: stats)
        self.stats = stats
        self.progress = progress
        selectedStageIndex = Self.restingStageIndex(in: progress)
        showLessonIfDue()
    }

    private static func restingStageIndex(in progress: PathProgress) -> Int {
        progress.currentStage?.index ?? max(progress.stages.count - 1, 0)
    }

    var stages: [PathStage] { progress.stages }

    var selectedStage: PathStage? {
        stages.indices.contains(selectedStageIndex) ? stages[selectedStageIndex] : nil
    }

    var session: PathSession {
        PathSessionBuilder.build(progress: progress, stats: stats, universe: instrument.drillUniverse, now: clock.now())
    }

    var sessionGoal: Int { makeSessionProgress().tally.goal }

    func lesson(for stage: PathStage) -> PathLesson? {
        stage.lessonID.flatMap(PathLessons.lesson(withID:))
    }

    func reload() {
        stats = progressRepository.loadAll(for: instrument)
        progress = progressBuilder.progress(for: instrument, stats: stats)
        selectedStageIndex = Self.restingStageIndex(in: progress)
        lessonOnShow = nil
        showLessonIfDue()
    }

    func select(_ stage: PathStage) {
        selectedStageIndex = stage.index
        lessonOnShow = nil
        showLessonIfDue()
    }

    func showLesson(for stage: PathStage) {
        lessonOnShow = lesson(for: stage)
    }

    func dismissLesson() {
        guard let lesson = lessonOnShow else { return }
        lessons.markSeen(lesson.id)
        lessonOnShow = nil
    }

    func sessionDrill() -> FocusedDrill {
        let planned = session
        let stageName = planned.stage.map { "stage \($0.number)" } ?? "review"
        return FocusedDrill(
            origin: .path,
            title: "Session",
            detail: planned.newItems.isEmpty
                ? "\(CompanionLook.name)'s \(stageName) session: \(planned.items.count) notes you have met. Only these are asked."
                : "\(CompanionLook.name)'s \(stageName) session: \(planned.items.count) notes, \(planned.newItems.count) of them new. Only these are asked.",
            items: planned.items,
            session: .count(makeSessionProgress())
        )
    }

    func sprintDrill(for stage: PathStage) -> FocusedDrill {
        let planned = PathSessionBuilder.sprint(for: stage)
        let passes = progress.status(of: stage) == .locked ? "\(SprintRun.target) right passes this stage early" : "The target is \(SprintRun.target) right"
        return FocusedDrill(
            origin: .path,
            title: "Sprint",
            detail: "Stage \(stage.number) sprint: \(Int(SprintRun.seconds)) seconds on its \(planned.items.count) notes. \(passes), and a miss costs only time.",
            items: planned.items,
            session: .sprint(makeSprintProgress(stage.id))
        )
    }

    func stageFreePlayDrill(for stage: PathStage) -> FocusedDrill {
        FocusedDrill(
            origin: .path,
            title: "Stage \(stage.number) free play",
            detail: "The \(stage.items.count) notes of stage \(stage.number), untimed, for as long as you like. Only these are asked.",
            items: stage.items,
            session: nil
        )
    }

    func unlockedNotesDrill() -> FocusedDrill {
        let unlocked = progress.unlockedItems
        return FocusedDrill(
            origin: .path,
            title: "Unlocked notes",
            detail: "The \(unlocked.count) notes of your finished Path stages. Only these are asked.",
            items: unlocked,
            session: nil
        )
    }

    private func showLessonIfDue() {
        guard let stage = selectedStage, progress.status(of: stage) != .locked, let lesson = lesson(for: stage) else { return }
        if !lessons.seenIDs().contains(lesson.id) {
            lessonOnShow = lesson
        }
    }
}
