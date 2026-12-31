//
//  audio_listenTests.swift
//  audio_listenTests
//

import Combine
import Foundation
import Testing
@testable import audio_listen

// MARK: - NoteConverter

struct NoteConverterTests {
    @Test func a440MapsToA4() {
        let result = NoteConverter.frequencyToNote(440, amplitude: 0.1, minAmplitude: 0.01)
        guard case .success(let note) = result else {
            Issue.record("Expected success")
            return
        }
        #expect(note.name == .a)
        #expect(note.octave == 4)
    }

    @Test func belowMinAmplitudeFails() {
        let result = NoteConverter.frequencyToNote(440, amplitude: 0.001, minAmplitude: 0.01)
        guard case .failure(let err) = result else {
            Issue.record("Expected failure")
            return
        }
        #expect(err == .belowThreshold)
    }

    @Test func lowOpenELikeFrequency() {
        let result = NoteConverter.frequencyToNote(82.41, amplitude: 0.05, minAmplitude: 0.01)
        guard case .success(let note) = result else {
            Issue.record("Expected success")
            return
        }
        #expect(note.name == .e)
        #expect(note.octave == 2)
    }
}

// MARK: - GameAllowedStringsStore (per instrument)

struct PerInstrumentAllowedStringsStoreTests {
    private let guitar = Instruments.guitar
    private let bass = Instrument(
        id: "bass",
        name: "Bass",
        strings: [
            Note(.g, octave: 2), Note(.d, octave: 2),
            Note(.a, octave: 1), Note(.e, octave: 1)
        ].map { GuitarString(openNote: $0, startFret: 0) },
        fretCount: 24
    )

    @Test func roundTripPersistsSubsetForInstrument() {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedStringsStore(defaults: defaults)
        let original: Set<Int> = [1, 4, 6]
        store.save(original, for: guitar)
        #expect(store.load(for: guitar) == original)
    }

    @Test func keysAreIndependentAcrossInstruments() {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedStringsStore(defaults: defaults)
        store.save([6, 5], for: guitar)
        store.save([4], for: bass)
        #expect(store.load(for: guitar) == Set([6, 5]))
        #expect(store.load(for: bass) == Set([4]))
    }

    @Test func missingKeyDefaultsToInstrumentDefaultChoice() {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedStringsStore(defaults: defaults)
        #expect(store.load(for: guitar) == guitar.defaultStringChoice.strings)
        #expect(store.load(for: bass) == bass.defaultStringChoice.strings)
    }

    @Test func outOfRangeValuesClampToInstrumentRange() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedStringsStore(defaults: defaults)
        defaults.set(try JSONEncoder().encode([3, 5, 6]), forKey: GameAllowedStringsStore.userDefaultsKey(for: bass))
        #expect(store.load(for: bass) == Set([3]))
    }

    @Test func onlyOutOfRangeValuesFallBackToDefault() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedStringsStore(defaults: defaults)
        defaults.set(try JSONEncoder().encode([7, 8, 99]), forKey: GameAllowedStringsStore.userDefaultsKey(for: bass))
        #expect(store.load(for: bass) == bass.defaultStringChoice.strings)
    }

    @Test func storedEmptyArrayLoadsAsEmptySet() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite"); return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(try JSONEncoder().encode([Int]()), forKey: GameAllowedStringsStore.userDefaultsKey(for: guitar))
        let store = GameAllowedStringsStore(defaults: defaults)
        #expect(store.load(for: guitar).isEmpty)
    }
}

// MARK: - GameAllowedNoteNamesStore

struct GameAllowedNoteNamesStoreTests {
    @Test func roundTripPersistsSubset() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedNoteNamesStore(defaults: defaults)
        let original: Set<NoteName> = [.c, .fSharp, .b]
        store.save(original)
        let loaded = store.load()
        #expect(loaded == original)
    }

    @Test func missingKeyDefaultsToAllNoteNames() {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = GameAllowedNoteNamesStore(defaults: defaults)
        #expect(store.load() == Set(NoteName.allCases))
    }

    @Test func emptyArrayRoundTripIsEmpty() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(try JSONEncoder().encode([Int]()), forKey: GameAllowedNoteNamesStore.userDefaultsKey)
        let store = GameAllowedNoteNamesStore(defaults: defaults)
        #expect(store.load().isEmpty)
    }

    @Test func onlyOutOfRangeValuesFallsBackToAll() throws {
        let suite = "test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Could not create UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(try JSONEncoder().encode([99, 100]), forKey: GameAllowedNoteNamesStore.userDefaultsKey)
        let store = GameAllowedNoteNamesStore(defaults: defaults)
        #expect(store.load() == Set(NoteName.allCases))
    }
}

// MARK: - ValidateNoteUseCase

struct ValidateNoteUseCaseTests {
    private let validate = ValidateNoteUseCase()
    private let guitar = Instruments.guitar

    private func prompt(_ direction: DrillDirection, string: Int, fret: Int) throws -> DrillPrompt {
        DrillPrompt(direction: direction, targetNote: try #require(guitar.note(at: string, fret: fret)), string: string)
    }

    private func note(string: Int, fret: Int) throws -> Note {
        try #require(guitar.note(at: string, fret: fret))
    }

    @Test func theTargetItselfIsRight() throws {
        #expect(validate.execute(detected: try note(string: 5, fret: 3), prompt: try prompt(.findPosition, string: 5, fret: 3), instrument: guitar))
    }

    @Test func theSameNameInAnotherOctaveIsWrong() throws {
        #expect(!validate.execute(detected: try note(string: 3, fret: 5), prompt: try prompt(.findPosition, string: 5, fret: 3), instrument: guitar))
    }

    @Test func fretTwelveAnswersAPromptForTheOpenString() throws {
        #expect(validate.execute(detected: try note(string: 6, fret: 12), prompt: try prompt(.findPosition, string: 6, fret: 0), instrument: guitar))
    }

    @Test func fretTwelveOfAnotherStringDoesNotAnswerIt() throws {
        #expect(!validate.execute(detected: try note(string: 1, fret: 12), prompt: try prompt(.findPosition, string: 6, fret: 0), instrument: guitar))
    }

    @Test func aFrettedTargetHasNoOctaveTwin() throws {
        #expect(!validate.execute(detected: try note(string: 6, fret: 15), prompt: try prompt(.findPosition, string: 6, fret: 3), instrument: guitar))
    }

    @Test func namingAShownOpenStringIsNotAnsweredAtFretTwelve() throws {
        #expect(!validate.execute(detected: try note(string: 6, fret: 12), prompt: try prompt(.nameNote, string: 6, fret: 0), instrument: guitar))
    }
}

// MARK: - DebouncedPitchDetector

private final class MockPitchDetector: PitchDetectorProtocol {
    let subject = PassthroughSubject<DetectedPitch, Never>()
    var currentPitch: AnyPublisher<DetectedPitch, Never> { subject.eraseToAnyPublisher() }

    func start() throws {}
    func stop() {}
}

struct DebouncedPitchDetectorTests {
    private static let stabilityDuration: TimeInterval = 0.05
    private let heldNote = Note(.a, octave: 4)

    private func receivedNotes(sending pitches: (MockPitchDetector, FakeClock) -> Void) throws -> [Note] {
        let mock = MockPitchDetector()
        let clock = FakeClock()
        let debounced = DebouncedPitchDetector(
            wrapping: mock,
            stabilityDuration: Self.stabilityDuration,
            scheduler: ImmediateScheduler.shared,
            clock: clock
        )
        var received: [Note] = []
        let subscription = debounced.currentPitch.sink { received.append($0.note) }
        try debounced.start()
        pitches(mock, clock)
        debounced.stop()
        subscription.cancel()
        return received
    }

    private func hear(_ note: Note, on mock: MockPitchDetector) {
        mock.subject.send(DetectedPitch(note: note, frequency: note.frequency, amplitude: 0.1))
    }

    @Test func emitsAfterStableSameNote() throws {
        let received = try receivedNotes { mock, clock in
            hear(heldNote, on: mock)
            clock.advance(by: Self.stabilityDuration * 2)
            hear(heldNote, on: mock)
        }
        #expect(received == [heldNote])
    }

    @Test func staysQuietWhileTheNoteHasNotBeenHeldLongEnough() throws {
        let received = try receivedNotes { mock, clock in
            hear(heldNote, on: mock)
            clock.advance(by: Self.stabilityDuration / 2)
            hear(heldNote, on: mock)
        }
        #expect(received.isEmpty)
    }

    @Test func aDifferentNoteRestartsTheWait() throws {
        let received = try receivedNotes { mock, clock in
            hear(heldNote, on: mock)
            clock.advance(by: Self.stabilityDuration * 2)
            hear(Note(.b, octave: 4), on: mock)
            clock.advance(by: Self.stabilityDuration / 2)
            hear(Note(.b, octave: 4), on: mock)
        }
        #expect(received.isEmpty)
    }
}
