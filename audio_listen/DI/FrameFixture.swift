#if DEBUG
import Combine
import Foundation

struct FrameFixture: Decodable {
    enum Progress: String, Decodable {
        case empty, nearYellowBelt, midway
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

    static let current: FrameFixture? = {
        guard let json = ProcessInfo.processInfo.environment[environmentVariable] else { return nil }
        do {
            return try JSONDecoder().decode(FrameFixture.self, from: Data(json.utf8))
        } catch {
            fatalError("\(environmentVariable) is not a valid frame fixture: \(error)")
        }
    }()

    let progress: Progress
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
        seedAchievements(for: instrument)
    }

    private func seedAchievements(for instrument: Instrument) {
        guard progress == .midway else { return }
        let store = AchievementProgressStore()
        let everythingEarned = AchievementProgress(
            bestStreak: Achievements.fiftyStreak.goal,
            bestDayCount: Achievements.hundredInADay.goal,
            currentDayStart: nil,
            currentDayCount: 0
        )
        let partWay = AchievementProgress(bestStreak: 12, bestDayCount: 37, currentDayStart: nil, currentDayCount: 0)
        store.save(everythingEarned, for: instrument, mode: .tapping)
        store.save(partWay, for: instrument, mode: .instrument)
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
        }
        let reachableKeys = Set(SelectNextPromptUseCase(instrument: instrument).candidates(
            allowedStrings: Set(1...instrument.stringCount),
            allowedNoteNames: Set(NoteName.allCases),
            maxFretInclusive: GameTargetFretBounds.limitedMaxFretInclusive
        ))
        var stats: [DrillItemKey: ItemStats] = [:]
        for (key, box) in zip(keys, boxes) where box > 0 && reachableKeys.contains(key) {
            stats[key] = ItemStats(box: box, attempts: box + 2, correct: box + 1, lastReactionTime: 1.4, lastSeenAt: Self.referenceDate)
        }
        return stats
    }

    private func seededHistory() -> [DailyRecord] {
        guard progress == .midway else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Self.referenceDate)
        return (1...14).compactMap { daysAgo in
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
