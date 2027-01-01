struct ProgressionDraft: Equatable {
    static let maximumLength = 12

    var key: Key
    private(set) var steps: [ProgressionStep]
    private(set) var selectedIndex: Int?

    init(key: Key, steps: [ProgressionStep]) {
        self.key = key
        self.steps = Array(steps.prefix(Self.maximumLength))
        self.selectedIndex = self.steps.isEmpty ? nil : 0
    }

    var isFull: Bool { steps.count >= Self.maximumLength }
    var selectedStep: ProgressionStep? { selectedIndex.map { steps[$0] } }
    var chordNames: [String] { steps.map { ChordNaming.displayName(step: $0, tonic: key.tonic) } }
    var canMoveSelectedEarlier: Bool { (selectedIndex ?? 0) > 0 }
    var canMoveSelectedLater: Bool { selectedIndex.map { $0 < steps.count - 1 } ?? false }

    mutating func select(_ index: Int) {
        guard steps.indices.contains(index) else { return }
        selectedIndex = index
    }

    mutating func add(_ step: ProgressionStep) {
        guard !isFull else { return }
        steps.append(step)
        selectedIndex = steps.count - 1
    }

    mutating func removeSelected() {
        guard let index = selectedIndex else { return }
        steps.remove(at: index)
        selectedIndex = steps.isEmpty ? nil : min(index, steps.count - 1)
    }

    mutating func moveSelected(by offset: Int) {
        guard let index = selectedIndex, steps.indices.contains(index + offset) else { return }
        steps.swapAt(index, index + offset)
        selectedIndex = index + offset
    }

    mutating func replaceSteps(with newSteps: [ProgressionStep]) {
        steps = Array(newSteps.prefix(Self.maximumLength))
        selectedIndex = steps.isEmpty ? nil : 0
    }
}
