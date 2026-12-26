//
//  DebouncedPitchDetector.swift
//  audio_listen
//
//  Decorator: wraps any PitchDetectorProtocol, only emits when same note stable for ~150ms.
//

import Combine
import Foundation

/// Decorator that debounces pitch detection: only emits when the same note is stable for a duration.
final class DebouncedPitchDetector: PitchDetectorProtocol {
    private let wrapped: PitchDetectorProtocol
    private let stabilityDuration: TimeInterval
    private let deliveredOnScheduler: (AnyPublisher<DetectedPitch, Never>) -> AnyPublisher<DetectedPitch, Never>
    private let clock: Clock
    
    private let pitchSubject = PassthroughSubject<DetectedPitch, Never>()
    var currentPitch: AnyPublisher<DetectedPitch, Never> {
        pitchSubject.eraseToAnyPublisher()
    }
    
    init<Delivery: Scheduler>(
        wrapping wrapped: PitchDetectorProtocol,
        stabilityDuration: TimeInterval = 0.15,
        scheduler: Delivery = DispatchQueue.main,
        clock: Clock = SystemClock()
    ) {
        self.wrapped = wrapped
        self.stabilityDuration = stabilityDuration
        self.deliveredOnScheduler = { $0.receive(on: scheduler).eraseToAnyPublisher() }
        self.clock = clock
    }
    
    func start() throws {
        deliveredOnScheduler(wrapped.currentPitch)
            .sink { [weak self] pitch in
                self?.handlePitch(pitch)
            }
            .store(in: &cancellables)
        try wrapped.start()
    }
    
    func stop() {
        wrapped.stop()
        cancellables.removeAll()
        lastNote = nil
        lastNoteTime = nil
        pendingWorkItem?.cancel()
        pendingWorkItem = nil
    }
    
    private var cancellables = Set<AnyCancellable>()
    private var lastNote: Note?
    private var lastNoteTime: Date?
    private var pendingWorkItem: DispatchWorkItem?
    
    private func handlePitch(_ pitch: DetectedPitch) {
        let now = clock.now()
        
        if lastNote == pitch.note {
            if let start = lastNoteTime {
                if now.timeIntervalSince(start) >= stabilityDuration {
                    pitchSubject.send(pitch)
                    lastNote = nil
                    lastNoteTime = nil
                    pendingWorkItem?.cancel()
                    pendingWorkItem = nil
                }
            }
        } else {
            lastNote = pitch.note
            lastNoteTime = now
            pendingWorkItem?.cancel()
            pendingWorkItem = nil
        }
    }
}
