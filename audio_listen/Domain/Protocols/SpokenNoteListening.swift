import Combine

protocol SpokenNoteListening: AnyObject {
    var noteNames: AnyPublisher<NoteName, Never> { get }
    var problems: AnyPublisher<String, Never> { get }
    func requestAccess() async -> Bool
    func start() throws
    func forgetWhatWasSaid()
    func stop()
}

enum SpokenAnswerCopy {
    static let stoppedListening = "Listening stopped. Tap Say it to listen again."
    static let denied = "To answer by voice, turn on Microphone and Speech Recognition for FretBoardMastery in Settings."
}
