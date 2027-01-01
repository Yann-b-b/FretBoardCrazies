import Combine
import Foundation

@MainActor
final class HandsFreeTurns {
    private let coordinator: HandsFreeCoordinator?
    private let cuePlayer: AnswerCuePlaying
    private let scheduler: DrillScheduler
    private let clock: Clock
    private var wrongNoteCueGate = WrongNoteCueGate()
    private var repeatPromptToken: AnyCancellable?
    private var listenAfterCueToken: AnyCancellable?

    init(coordinator: HandsFreeCoordinator?, cuePlayer: AnswerCuePlaying, scheduler: DrillScheduler, clock: Clock) {
        self.coordinator = coordinator
        self.cuePlayer = cuePlayer
        self.scheduler = scheduler
        self.clock = clock
    }

    var isOn: Bool { coordinator?.isOn == true }
    var isSpeaking: Bool { coordinator?.isSpeaking == true }

    func tellWhenSpeakingChanges(_ tell: @escaping (Bool) -> Void) {
        coordinator?.onSpeakingChange = tell
    }

    func askedAloud(_ prompt: DrillPrompt) -> DrillPrompt {
        guard let coordinator, coordinator.isOn else { return prompt }
        return coordinator.askedAloud(prompt)
    }

    func say(_ prompt: DrillPrompt, mentioning mention: PromptStringMention, whenFinished: @escaping () -> Void) {
        coordinator?.sayPrompt(prompt, mentioning: mention, whenFinished: whenFinished)
    }

    func stopSpeaking() {
        coordinator?.stop()
    }

    func afterAnUnansweredWait(_ sayAgain: @escaping () -> Void) {
        guard isOn else { return }
        repeatPromptToken = scheduler.scheduleAfter(HandsFreeSettings.secondsBeforeAnUnansweredPromptIsRepeated, sayAgain)
    }

    func forgetWhatWasWaitingToHappen() {
        repeatPromptToken = nil
        listenAfterCueToken = nil
    }

    func listeningResumed() {
        wrongNoteCueGate.listeningResumed(at: clock.now())
    }

    func heardRightNote(_ note: Note, at now: Date) {
        wrongNoteCueGate.heardRightNote(note, at: now)
    }

    func wrongNoteDeservesCue(_ note: Note) -> Bool {
        wrongNoteCueGate.wrongNoteDeservesCue(note, at: clock.now())
    }

    func sound(_ cue: AnswerCue, holdingListening stopHearing: () -> Void, thenListenAgain listenAgain: @escaping () -> Void) {
        guard isOn else { return }
        cuePlayer.play(cue)
        guard cue.secondsHeldFromListening > 0 else { return }
        stopHearing()
        listenAfterCueToken = scheduler.scheduleAfter(cue.secondsHeldFromListening) { [weak self] in
            self?.listenAfterCueToken = nil
            listenAgain()
        }
    }
}
