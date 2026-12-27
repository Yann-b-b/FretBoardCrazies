import Combine
import Foundation

final class SessionProgress: ObservableObject {
    @Published private(set) var tally: SessionTally

    init(tally: SessionTally) {
        self.tally = tally
    }

    func recordCorrect() -> Bool {
        tally.recordCorrect()
    }
}
