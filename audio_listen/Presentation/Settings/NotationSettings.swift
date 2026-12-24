import Combine

final class NotationSettings: ObservableObject {
    @Published var style: NotationStyle {
        didSet { store.save(style) }
    }

    private let store: NotationStyleStore

    init(store: NotationStyleStore) {
        self.store = store
        self.style = store.load()
    }
}
