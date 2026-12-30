#if DEBUG
import Combine
import Foundation

struct FrameFixture: Decodable {
    enum Progress: String, Decodable {
        case empty, nearYellowBelt, midway, mastered
    }

    enum Microphone: String, Decodable {
        case granted, denied, unavailable
    }

    struct ScriptedPitch: Decodable {
        let midiNumber: Int
        let centsOffset: Double
        let amplitude: Float
    }

    static let environmentVariable = "FRAME_FIXTURE"
    static let successHoldSeconds: TimeInterval = 4
    static let frozenNow: Date = {
        let noonOnTheDayTheBaselinesWereApproved = DateComponents(year: 2026, month: 12, day: 24, hour: 12)
        guard let date = Calendar.current.date(from: noonOnTheDayTheBaselinesWereApproved) else {
            fatalError("The frame fixture's frozen date does not exist in the current calendar")
        }
        return date
    }()

    static let audioEngineStartFailure = NSError(domain: "com.apple.coreaudio.avfaudio", code: -10851)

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
        let startFailure = microphone == .unavailable ? Self.audioEngineStartFailure : nil
        let sequence = RepeatableUnitSequence()
        return LaunchOverrides(
            clock: FixedClock(date: Self.frozenNow),
            startingCombo: startingCombo,
            successHoldSeconds: Self.successHoldSeconds,
            randomUnit: { sequence.next() },
            nameNoteProbability: nameNoteOnly ? 1 : nil,
            ambientMotionEnabled: false,
            homeIndicatorHidden: true,
            comboSoundsEnabled: false,
            microphonePermission: FixedMicrophonePermission(status: microphone == .denied ? .denied : .granted),
            makePitchDetector: { ScriptedPitchDetector(pitches: scriptedPitches, startFailure: startFailure) }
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
        case .mastered:
            boxes = Array(repeating: DrillTuning.maxBox, count: keys.count)
        case .midway:
            boxes = keys.indices.map { ($0 * 7 + $0 / 5) % (DrillTuning.maxBox + 1) }
        }
        var stats: [DrillItemKey: ItemStats] = [:]
        for (key, box) in zip(keys, boxes) where box > 0 {
            stats[key] = ItemStats(box: box, attempts: box + 2, correct: box + 1, lastReactionTime: 1.4, lastSeenAt: Self.frozenNow)
        }
        return stats
    }

    private func seededHistory() -> [DailyRecord] {
        guard progress == .midway else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Self.frozenNow)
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

private struct FixedMicrophonePermission: MicrophonePermissionRequesting {
    let status: MicrophonePermissionStatus
    func request() async -> MicrophonePermissionStatus { status }
}

private final class ScriptedPitchDetector: PitchDetectorProtocol {
    private static let emitInterval: TimeInterval = 0.25

    private let pitches: [FrameFixture.ScriptedPitch]
    private let subject = PassthroughSubject<DetectedPitch, Never>()
    private let startFailure: Error?
    private var timer: AnyCancellable?
    private var nextIndex = 0

    init(pitches: [FrameFixture.ScriptedPitch], startFailure: Error?) {
        self.pitches = pitches
        self.startFailure = startFailure
    }

    var currentPitch: AnyPublisher<DetectedPitch, Never> { subject.eraseToAnyPublisher() }

    func start() throws {
        if let startFailure { throw startFailure }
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
