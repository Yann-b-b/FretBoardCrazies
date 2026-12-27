import Combine
import Foundation

@MainActor
final class BackingTrackSession: ObservableObject {
    private static let pollSeconds: TimeInterval = 0.01

    @Published private(set) var position: BackingTrackPosition?
    @Published private(set) var tempo: Int
    @Published private(set) var audioProblem: String?
    @Published var clickEnabled = true

    private let clock: Clock
    private let scheduler: DrillScheduler
    private let player: ChordAudioPlaying
    private var chords: [[Int]] = []
    private var run: BackingTrackRun?
    private var lastBeatSounded: Int?
    private var polling: AnyCancellable?

    init(clock: Clock, scheduler: DrillScheduler, player: ChordAudioPlaying, tempo: Int = BackingTrackRun.defaultTempo) {
        self.clock = clock
        self.scheduler = scheduler
        self.player = player
        self.tempo = BackingTrackRun.clamped(tempo)
    }

    var isPlaying: Bool { position != nil }

    func start(chords: [[Int]]) {
        stop()
        guard !chords.isEmpty else { return }
        do {
            try player.prepare()
        } catch {
            audioProblem = "Sound could not start: \(error.localizedDescription)"
            return
        }
        audioProblem = nil
        self.chords = chords
        run = BackingTrackRun(tempo: tempo, startedAt: clock.now())
        soundCurrentBeat()
        polling = scheduler.scheduleRepeating(every: Self.pollSeconds) { [weak self] in
            MainActor.assumeIsolated { self?.soundCurrentBeat() }
        }
    }

    func stop() {
        guard run != nil else { return }
        polling = nil
        run = nil
        lastBeatSounded = nil
        position = nil
        player.stop()
    }

    func setTempo(_ newTempo: Int) {
        tempo = BackingTrackRun.clamped(newTempo)
        run?.changeTempo(to: tempo, now: clock.now())
    }

    func audition(_ midiNumbers: [Int]) {
        do {
            try player.prepare()
            audioProblem = nil
            player.play(midiNumbers: midiNumbers)
        } catch {
            audioProblem = "Sound could not start: \(error.localizedDescription)"
        }
    }

    private func soundCurrentBeat() {
        guard let run else { return }
        let now = clock.now()
        let beat = run.beatsElapsed(now: now)
        guard beat != lastBeatSounded else { return }
        lastBeatSounded = beat
        let current = run.position(now: now, chordCount: chords.count)
        position = current
        let startsABar = current.beat == 0
        if startsABar {
            player.play(midiNumbers: chords[current.chordIndex])
        }
        if clickEnabled {
            player.click(accented: startsABar)
        }
    }
}
