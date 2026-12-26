import Combine

final class StyleSettings: ObservableObject {
    @Published private(set) var selection: StyleSelection

    private let store: StyleSelectionStore

    init(store: StyleSelectionStore) {
        self.store = store
        self.selection = store.load()
    }

    func choose(_ cosmetic: Cosmetic) {
        selection.choose(cosmetic)
        store.save(selection)
    }
}
