struct PromptSequence: Equatable {
    let items: [DrillItemKey]
    private(set) var askedCount = 0

    init(items: [DrillItemKey]) {
        self.items = items
    }

    mutating func next() -> DrillItemKey? {
        guard !items.isEmpty else { return nil }
        let item = items[askedCount % items.count]
        askedCount += 1
        return item
    }
}
