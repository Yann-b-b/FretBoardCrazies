import Combine

final class SilentSpokenNoteListener: SpokenNoteListening {
    private let isAllowed: Bool

    init(isAllowed: Bool) {
        self.isAllowed = isAllowed
    }

    var noteNames: AnyPublisher<NoteName, Never> { Empty(completeImmediately: false).eraseToAnyPublisher() }
    var problems: AnyPublisher<String, Never> { Empty(completeImmediately: false).eraseToAnyPublisher() }
    func requestAccess() async -> Bool { isAllowed }
    func start() throws {}
    func forgetWhatWasSaid() {}
    func stop() {}
}
