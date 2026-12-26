#if DEBUG
import Combine
import Foundation

struct FrameFixture: Decodable {
    enum Progress: String, Decodable {
        case empty, nearYellowBelt, midway, complete
    }

    enum Collection: String, Decodable {
        case none, partEarned, allEarned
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
    let nameNoteOnly: Bool
    let microphone: Microphone
    let pitches: [ScriptedPitch]

    var overrides: LaunchOverrides {
        let scriptedPitches = pitches
        let sequence = RepeatableUnitSequence()
        return LaunchOverrides(
            clock: FixedClock(date: Self.referenceDate),
            scheduler: HeldScheduler(),
            startingCombo: startingCombo,
            randomUnit: { sequence.next() },
            nameNoteProbability: nameNoteOnly ? 1 : nil,
            ambientMotionEnabled: false,
            soundEffectsEnabled: false,
            questsForDay: { _ in Self.quests },
            homeIndicatorHidden: true,
            scrollRestGrid: Self.scrollRestGrid,
            microphonePermission: FixedMicrophonePermission(status: microphone == .granted ? .granted : .denied),
            makePitchDetector: { ScriptedPitchDetector(pitches: scriptedPitches) }
        )
    }

    func seedPersistentState() {
        let defaults = UserDefaults.standard
        if let bundleIdentifier = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: bundleIdentifier)
        }
        let instrument = SelectedInstrumentStore().selectedInstrument
        UserDefaultsDrillProgressRepository().save(seededStats(for: instrument), for: instrument)
        do {
            let history = try JSONEncoder().encode(seededHistory())
            defaults.set(history, forKey: DailyHistoryStore.userDefaultsKey(for: instrument))
        } catch {
            fatalError("Could not encode seeded history: \(error)")
        }
        seedCollection()
    }

    private func seedCollection() {
        let defaults = UserDefaults.standard
        defaults.set(subscribed, forKey: SimulatedSubscriptionService.userDefaultsKey)
        let record = seededRecord()
        PlayerRecordStore().save(record)
        if !unseenUnlocks {
            SeenUnlocksStore().markSeen(CollectionAccess(record: record, isPro: subscribed).earnedIDs())
        }
    }

    private func seededRecord() -> PlayerRecord {
        switch collection {
        case .none:
            return .none
        case .partEarned:
            let activity = QuestActivity(correctCount: 12, bestCombo: 9, fastAnswers: 10, strings: [5, 6], noteNames: [.c, .d, .e, .g])
            return PlayerRecord(
                totalCorrect: 620,
                bestCombo: 27,
                bestDayCount: 64,
                practiceDayCount: 8,
                bestBeltRank: Belt.green.rawValue,
                masteredStringCount: 0,
                questsCompleted: 7,
                perfectDayCount: 0,
                today: QuestDay(
                    dayStart: Calendar.current.startOfDay(for: Self.referenceDate),
                    activity: activity,
                    completedQuestIDs: Self.quests.filter { $0.isComplete(in: activity) }.map(\.id)
                )
            )
        case .allEarned:
            return PlayerRecord(
                totalCorrect: 2400,
                bestCombo: 61,
                bestDayCount: 130,
                practiceDayCount: 34,
                bestBeltRank: Belt.black.rawValue,
                masteredStringCount: 6,
                questsCompleted: 30,
                perfectDayCount: 4,
                today: nil
            )
        }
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

    private func seededHistory() -> [DailyRecord] {
        guard progress == .midway || progress == .complete else { return [] }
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
