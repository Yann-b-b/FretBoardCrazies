#if DEBUG
import Combine
import Foundation

struct FrameFixture: Decodable {
    enum Progress: String, Decodable {
        case empty, nearYellowBelt, pathFirstStageNearlyLearned, pathStarted, pathAhead, pathPastFirstBoss, midway, complete
    }

    enum Collection: String, Decodable {
        case none, trophyReady, giftReady, partEarned, allEarned, veteran
    }

    enum Microphone: String, Decodable {
        case granted, denied
    }

    struct ScriptedPitch: Decodable {
        let midiNumber: Int
        let centsOffset: Double
        let amplitude: Float
    }

    static let environmentVariable = "FRAME_FIXTURE"
    static let scrollRestGrid: Double = 20
    static let referenceDate: Date = {
        let noonOnTheReferenceDay = DateComponents(year: 2026, month: 6, day: 15, hour: 12)
        guard let date = Calendar.current.date(from: noonOnTheReferenceDay) else {
            fatalError("The frame fixture's reference day does not exist in the current calendar")
        }
        return date
    }()
    private static let quests = [QuestCatalogue.volumePool[0], QuestCatalogue.speedPool[0], QuestCatalogue.breadthPool[0]]
    private static let seededHistoryDays = 30
    private static let fastestSeededReaction = 0.9
    private static let seededReactionSteps = 6
    private static let seededReactionStep = 0.3
    private static let everyNthSeededNoteIsRusty = 5
    private static let rustyDaysAgo = 10
    private static let seededOpenStringReaction = 0.7
    private static let seededReactionPerFret = 0.3
    private static let firstFretStillBeingLearned = 8

    static let current: FrameFixture? = {
        guard let json = ProcessInfo.processInfo.environment[environmentVariable] else { return nil }
        do {
            return try JSONDecoder().decode(FrameFixture.self, from: Data(json.utf8))
        } catch {
            fatalError("\(environmentVariable) is not a valid frame fixture: \(error)")
        }
    }()

    let progress: Progress
    let collection: Collection
    let subscribed: Bool
    let unseenUnlocks: Bool
    let startingCombo: Int
    let startingComboOfLaterRuns: Int?
    let clockRate: Double?
    let startingFastAnswers: Int
    let startingTab: String?
    let startingTool: String?
    let motion: Bool
    let showsTouches: Bool
    let nameNoteOnly: Bool
    let microphone: Microphone
    let spokenAnswersRefused: Bool
    let pitches: [ScriptedPitch]
    let leftHanded: Bool
    let tuning: String?
    let customTuning: [Int]?
    let habit: Habit?
    let sprint: Sprint?
    let path: PathOptions?
    let ownsBoardsThroughTrophies: Bool
    let slowsDownUpTheNeck: Bool

    var overrides: LaunchOverrides {
        let scriptedPitches = pitches
        let sequence = RepeatableUnitSequence()
        let spokenAnswersAllowed = !spokenAnswersRefused
        return LaunchOverrides(
            clock: motion ? RunningClock(startingAt: Self.referenceDate, rate: clockRate ?? 1) : FixedClock(date: Self.referenceDate),
            scheduler: motion ? TimerDrillScheduler() : HeldScheduler(),
            startingCombo: startingCombo,
            startingComboOfLaterRuns: startingComboOfLaterRuns,
            startingFastAnswers: startingFastAnswers,
            startingSprintRun: startingSprintRun,
            startingTab: startingTab.flatMap(AppTab.init(rawValue:)),
            showsTouches: showsTouches,
            randomUnit: { sequence.next() },
            nameNoteProbability: nameNoteOnly ? 1 : nil,
            ambientMotionEnabled: motion,
            soundEffectsEnabled: false,
            questsForDay: { _ in Self.quests },
            homeIndicatorHidden: true,
            scrollRestGrid: motion ? nil : Self.scrollRestGrid,
            microphonePermission: FixedMicrophonePermission(status: microphone == .granted ? .granted : .denied),
            reminderScheduler: reminderScheduler,
            makePitchDetector: { ScriptedPitchDetector(pitches: scriptedPitches) },
            questionSoundSession: UnchangedQuestionSoundSession(),
            makeSpokenNoteListener: { _ in SilentSpokenNoteListener(isAllowed: spokenAnswersAllowed) }
        )
    }

    func seedPersistentState() {
        let defaults = UserDefaults.standard
        if let bundleIdentifier = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: bundleIdentifier)
        }
        seedTuning()
        let instrument = SelectedInstrumentStore().selectedInstrument
        let stats = slowingDownUpTheNeck(seededStats(for: instrument), on: instrument)
        UserDefaultsDrillProgressRepository().save(stats, for: instrument)
        do {
            let history = try JSONEncoder().encode(seededHistory())
            defaults.set(history, forKey: DailyHistoryStore.userDefaultsKey(for: instrument))
        } catch {
            fatalError("Could not encode seeded history: \(error)")
        }
        seedPath(for: instrument)
        seedSprintBest(for: instrument, stats: stats)
        seedCollection(standing: InstrumentStanding.from(stats: stats, instrument: instrument, path: pathProgressBuilder))
        seedHandedness()
    }

    private func seedCollection(standing: InstrumentStanding) {
        let defaults = UserDefaults.standard
        defaults.set(subscribed, forKey: SimulatedSubscriptionService.userDefaultsKey)
        let record = withBoardsKept(withPracticeTotals(withHabit(seededRecord())).recordingStanding(standing))
        PlayerRecordStore().save(record)
        if !unseenUnlocks {
            SeenUnlocksStore().markSeen(CollectionAccess(record: record, pathStars: SprintBestStore().totalStars(), bonusStars: BonusStarStore().totalStars(), isPro: subscribed).earnedIDs())
        }
    }

    private func withBoardsKept(_ record: PlayerRecord) -> PlayerRecord {
        var seeded = record
        seeded.boardIDsKeptFromTrophies = ownsBoardsThroughTrophies ? nil : []
        return seeded
    }

    private func seededRecord() -> PlayerRecord {
        switch collection {
        case .none:
            return .none
        case .trophyReady:
            let activity = QuestActivity(correctCount: 9, bestCombo: 4, fastAnswers: 6, strings: [6], noteNames: [.e, .f, .g])
            return PlayerRecord(totalCorrect: 9, bestCombo: 4, bestDayCount: 9, practiceDayCount: 1, today: questDay(activity))
        case .giftReady:
            let activity = QuestActivity(correctCount: 19, bestCombo: 9, fastAnswers: 12, strings: [5, 6], noteNames: [.c, .d, .e, .g])
            return PlayerRecord(
                totalCorrect: 64,
                bestCombo: 9,
                bestDayCount: 26,
                practiceDayCount: 2,
                questsCompleted: 2,
                today: questDay(activity)
            )
        case .partEarned:
            let activity = QuestActivity(correctCount: 12, bestCombo: 9, fastAnswers: 10, strings: [5, 6], noteNames: [.c, .d, .e, .g])
            return PlayerRecord(
                totalCorrect: 620,
                bestCombo: 27,
                bestDayCount: 64,
                practiceDayCount: 8,
                bestBeltRank: Belt.green.rawValue,
                questsCompleted: 7,
                today: questDay(activity)
            )
        case .allEarned:
            return PlayerRecord(
                totalCorrect: 5200,
                bestCombo: 104,
                bestDayCount: 130,
                practiceDayCount: 104,
                bestBeltRank: Belt.black.rawValue,
                masteredNoteCount: 72,
                masteredStringCount: 6,
                questsCompleted: Gifts.outfitCount * Gifts.questsPerGift,
                perfectDayCount: 4
            )
        case .veteran:
            return PlayerRecord(
                totalCorrect: 31_400,
                bestCombo: 104,
                bestDayCount: 212,
                practiceDayCount: 231,
                bestBeltRank: Belt.black.rawValue,
                masteredNoteCount: 72,
                masteredStringCount: 6,
                questsCompleted: (Gifts.outfitCount + 63) * Gifts.questsPerGift + 1,
                perfectDayCount: 40,
                blackBeltInstrumentIDs: ["guitar", "bass"],
                finishedPathInstrumentIDs: ["guitar"]
            )
        }
    }

    private func questDay(_ activity: QuestActivity) -> QuestDay {
        QuestDay(
            dayStart: Calendar.current.startOfDay(for: Self.referenceDate),
            activity: activity,
            completedQuestIDs: Self.quests.filter { $0.isComplete(in: activity) }.map(\.id)
        )
    }

    private func seededStats(for instrument: Instrument) -> [DrillItemKey: ItemStats] {
        let keys = (1...instrument.stringCount).flatMap { string in
            NoteName.allCases.map { DrillItemKey(noteName: $0, string: string) }
        }
        let boxes: [Int]
        switch progress {
        case .empty:
            boxes = []
        case .nearYellowBelt:
            let yellowPoints = Belt.thresholds[Belt.yellow.rawValue] * Double(keys.count * DrillTuning.maxBox)
            boxes = Array(repeating: 1, count: Int(yellowPoints.rounded(.up)) - 1)
        case .pathFirstStageNearlyLearned:
            return seededFirstStageStats(for: instrument, notesStillToLearn: 2)
        case .pathStarted:
            return seededPathStats(for: instrument, learnedStageNumbers: [1, 2], attemptedStageNumber: 3)
        case .pathAhead:
            return seededPathStats(for: instrument, learnedStageNumbers: [1, 3], attemptedStageNumber: 2)
        case .pathPastFirstBoss:
            let stagesBeforeTheFirstBoss = GuidedPath.stages(for: instrument).prefix { $0.kind != .boss }.map(\.number)
            return seededPathStats(
                for: instrument,
                learnedStageNumbers: Set(stagesBeforeTheFirstBoss),
                attemptedStageNumber: stagesBeforeTheFirstBoss.count + 2
            )
        case .midway:
            boxes = keys.indices.map { ($0 * 7 + $0 / 5) % (DrillTuning.maxBox + 1) }
        case .complete:
            boxes = Array(repeating: DrillTuning.maxBox, count: keys.count)
        }
        let reachableKeys = Set(SelectNextPromptUseCase(instrument: instrument).candidates(
            allowedStrings: Set(1...instrument.stringCount),
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: GameTargetFretBounds.limitedMaxFretInclusive
        ))
        var stats: [DrillItemKey: ItemStats] = [:]
        let rustySince = Calendar.current.date(byAdding: .day, value: -Self.rustyDaysAgo, to: Self.referenceDate) ?? Self.referenceDate
        for (index, (key, box)) in zip(keys, boxes).enumerated() where box > 0 && reachableKeys.contains(key) {
            let reaction = Self.fastestSeededReaction + Double(index % Self.seededReactionSteps) * Self.seededReactionStep
            let lastSeenAt = progress == .midway && index % Self.everyNthSeededNoteIsRusty == 0 ? rustySince : Self.referenceDate
            stats[key] = ItemStats(box: box, attempts: box + 2, correct: box + 1, lastReactionTime: reaction, lastSeenAt: lastSeenAt)
        }
        return stats
    }

    private func slowingDownUpTheNeck(_ stats: [DrillItemKey: ItemStats], on instrument: Instrument) -> [DrillItemKey: ItemStats] {
        guard slowsDownUpTheNeck else { return stats }
        return Dictionary(uniqueKeysWithValues: stats.map { key, seeded in
            let fret = instrument.lowestFret(of: key) ?? 0
            var paced = seeded
            paced.smoothedReactionTime = Self.seededOpenStringReaction + Double(fret) * Self.seededReactionPerFret
            paced.box = fret >= Self.firstFretStillBeingLearned ? min(seeded.box, DrillTuning.maxBox - 1) : seeded.box
            return (key, paced)
        })
    }

    private func seededPathStats(for instrument: Instrument, learnedStageNumbers: Set<Int>, attemptedStageNumber: Int) -> [DrillItemKey: ItemStats] {
        let stages = GuidedPath.stages(for: instrument)
        var stats: [DrillItemKey: ItemStats] = [:]
        for stage in stages where learnedStageNumbers.contains(stage.number) {
            for key in stage.items {
                stats[key] = ItemStats(box: 3, attempts: 6, correct: 5, lastReactionTime: 1.4, lastSeenAt: Self.referenceDate)
            }
        }
        let attemptedStage = stages.first { $0.number == attemptedStageNumber }
        if let firstNewNote = attemptedStage?.items.first(where: { stats[$0] == nil }) {
            stats[firstNewNote] = ItemStats(box: 1, attempts: 3, correct: 1, lastReactionTime: 2.6, lastSeenAt: Self.referenceDate)
        }
        return stats
    }

    private func seededFirstStageStats(for instrument: Instrument, notesStillToLearn: Int) -> [DrillItemKey: ItemStats] {
        guard let firstStage = GuidedPath.stages(for: instrument).first else { return [:] }
        let learned = ItemStats(box: 3, attempts: 6, correct: 5, lastReactionTime: 1.4, lastSeenAt: Self.referenceDate)
        let oneAnswerShort = ItemStats(box: 1, attempts: 3, correct: 1, lastReactionTime: 2.6, lastSeenAt: Self.referenceDate)
        let learnedCount = firstStage.items.count - notesStillToLearn
        return Dictionary(uniqueKeysWithValues: firstStage.items.enumerated().map { index, key in
            (key, index < learnedCount ? learned : oneAnswerShort)
        })
    }

    var hasPractisedOnEarlierDays: Bool { progress == .midway || progress == .complete }

    private func seededHistory() -> [DailyRecord] {
        guard hasPractisedOnEarlierDays else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Self.referenceDate)
        return (1...Self.seededHistoryDays).compactMap { daysAgo in
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { return nil }
            let reps = 20 + (daysAgo * 13) % 45
            return DailyRecord(
                dayStart: day,
                reps: reps,
                reactionSum: Double(reps) * (1.2 + Double(daysAgo) * 0.08),
                reactionCount: reps,
                masteredSnapshot: max(0, 30 - daysAgo * 2)
            )
        }
    }
}

private final class RepeatableUnitSequence {
    private static let multiplier: UInt64 = 6364136223846793005
    private static let increment: UInt64 = 1442695040888963407
    private static let unitDivisor = Double(1 << 24)

    private var state: UInt64 = 20261224

    func next() -> Double {
        state = state &* Self.multiplier &+ Self.increment
        return Double(state >> 40) / Self.unitDivisor
    }
}

private struct FixedClock: Clock {
    let date: Date
    func now() -> Date { date }
}

private struct RunningClock: Clock {
    let startingAt: Date
    let rate: Double
    private let launchedAt = Date()

    func now() -> Date {
        startingAt.addingTimeInterval(Date().timeIntervalSince(launchedAt) * rate)
    }
}

private struct HeldScheduler: DrillScheduler {
    func scheduleRepeating(every interval: TimeInterval, _ tick: @escaping () -> Void) -> AnyCancellable {
        AnyCancellable {}
    }

    func scheduleAfter(_ delay: TimeInterval, _ run: @escaping () -> Void) -> AnyCancellable {
        AnyCancellable {}
    }
}

private struct FixedMicrophonePermission: MicrophonePermissionRequesting {
    let status: MicrophonePermissionStatus
    func request() async -> MicrophonePermissionStatus { status }
}

private final class ScriptedPitchDetector: PitchDetectorProtocol {
    private static let emitInterval: TimeInterval = 0.25

    private let pitches: [FrameFixture.ScriptedPitch]
    private let subject = PassthroughSubject<DetectedPitch, Never>()
    private var timer: AnyCancellable?
    private var nextIndex = 0

    init(pitches: [FrameFixture.ScriptedPitch]) {
        self.pitches = pitches
    }

    var currentPitch: AnyPublisher<DetectedPitch, Never> { subject.eraseToAnyPublisher() }

    func start() throws {
        guard !pitches.isEmpty else { return }
        timer = Timer.publish(every: Self.emitInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.emitNext() }
    }

    func stop() {
        timer = nil
    }

    private func emitNext() {
        let scripted = pitches[nextIndex % pitches.count]
        nextIndex += 1
        guard let note = Note.from(midiNumber: scripted.midiNumber) else { return }
        let frequency = note.frequency * pow(2, scripted.centsOffset / 1200)
        subject.send(DetectedPitch(note: note, frequency: frequency, amplitude: scripted.amplitude))
    }
}
#endif
