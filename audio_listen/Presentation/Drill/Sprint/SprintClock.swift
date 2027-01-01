import Combine
import Foundation

@MainActor
final class SprintClock {
    let sprint: SprintProgress?

    private let clock: Clock
    private let scheduler: DrillScheduler
    private var tickToken: AnyCancellable?

    init(sprint: SprintProgress?, clock: Clock, scheduler: DrillScheduler) {
        self.sprint = sprint
        self.clock = clock
        self.scheduler = scheduler
    }

    var isFinished: Bool { sprint?.isFinished == true }

    func begin(onEveryTick tick: @escaping () -> Void) -> Bool {
        guard let sprint else { return true }
        sprint.begin(now: clock.now())
        guard !sprint.isFinished else { return false }
        tickToken = scheduler.scheduleRepeating(every: SprintProgress.tickSeconds, tick)
        return true
    }

    func finishIfOver() -> Bool {
        guard let sprint else { return false }
        return sprint.finishIfOver(now: clock.now())
    }

    func finish() {
        sprint?.finish(now: clock.now())
    }

    func stopTicking() {
        tickToken = nil
    }
}
