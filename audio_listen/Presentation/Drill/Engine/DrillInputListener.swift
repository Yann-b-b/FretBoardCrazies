import Combine
import Foundation

@MainActor
final class DrillInputListener {
    private let input: NoteInputSource
    private var subscription: AnyCancellable?
    private(set) var isEngineRunning = false

    init(input: NoteInputSource) {
        self.input = input
    }

    func startEngineIfNeeded() throws -> Bool {
        guard !isEngineRunning else { return false }
        try input.start()
        isEngineRunning = true
        return true
    }

    func hear(_ handle: @escaping (Note) -> Void) {
        subscription = input.notes
            .receive(on: DispatchQueue.main)
            .sink(receiveValue: handle)
    }

    func stopHearing() {
        subscription?.cancel()
        subscription = nil
    }

    func forgetTheEngine() {
        isEngineRunning = false
    }

    func stopTheSource() {
        input.stop()
    }
}
