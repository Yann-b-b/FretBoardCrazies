import Combine
import Foundation

final class UnlockNotices: ObservableObject {
    @Published private(set) var newIDs: Set<String> = []

    private let playerRecordStore: PlayerRecordStore
    private let seenStore: SeenUnlocksStore
    private var isPro = false
    private var subscriptions: Set<AnyCancellable> = []

    init(playerRecordStore: PlayerRecordStore, seenStore: SeenUnlocksStore, isPro: AnyPublisher<Bool, Never>, storedDataChanged: AnyPublisher<Void, Never>) {
        self.playerRecordStore = playerRecordStore
        self.seenStore = seenStore
        isPro
            .sink { [weak self] isPro in
                self?.isPro = isPro
                self?.refresh()
            }
            .store(in: &subscriptions)
        storedDataChanged
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.refresh() }
            .store(in: &subscriptions)
        refresh()
    }

    func markSeen(_ ids: Set<String>) {
        guard !ids.isDisjoint(with: newIDs) else { return }
        seenStore.markSeen(ids)
        refresh()
    }

    private func refresh() {
        let earned = CollectionAccess(record: playerRecordStore.load(), isPro: isPro).earnedIDs()
        let unseen = earned.subtracting(seenStore.seenIDs())
        if unseen != newIDs {
            newIDs = unseen
        }
    }
}
