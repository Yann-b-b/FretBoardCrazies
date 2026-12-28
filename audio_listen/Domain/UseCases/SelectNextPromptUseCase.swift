import Foundation

struct SelectNextPromptUseCase {
    let maxBox: Int
    let nameNoteProbability: Double
    let instrument: Instrument

    init(maxBox: Int = DrillTuning.maxBox, nameNoteProbability: Double = 0.25, instrument: Instrument = Instruments.guitar) {
        self.maxBox = maxBox
        self.nameNoteProbability = nameNoteProbability
        self.instrument = instrument
    }

    func candidates(
        allowedStrings: Set<Int>,
        allowedNoteNames: Set<NoteName>,
        maxFretInclusive: Int,
        minFretInclusive: Int = 0
    ) -> [DrillItemKey] {
        var result: [DrillItemKey] = []
        for string in allowedStrings.sorted() {
            for fret in minFretInclusive...maxFretInclusive {
                guard let note = instrument.note(at: string, fret: fret) else { continue }
                guard allowedNoteNames.contains(note.name) else { continue }
                let key = DrillItemKey(noteName: note.name, string: string)
                if !result.contains(key) {
                    result.append(key)
                }
            }
        }
        return result
    }

    func next(
        allowedStrings: Set<Int>,
        allowedNoteNames: Set<NoteName>,
        maxFretInclusive: Int,
        minFretInclusive: Int = 0,
        excluding excludedKey: DrillItemKey? = nil,
        onlyItems: Set<DrillItemKey>? = nil,
        stats: [DrillItemKey: ItemStats],
        now _: Date,
        randomUnit: () -> Double
    ) -> DrillPrompt? {
        let allKeys = candidates(
            allowedStrings: allowedStrings,
            allowedNoteNames: allowedNoteNames,
            maxFretInclusive: maxFretInclusive,
            minFretInclusive: minFretInclusive
        ).filter { onlyItems?.contains($0) ?? true }
        let otherKeys = allKeys.filter { $0 != excludedKey }
        let keys = otherKeys.isEmpty ? allKeys : otherKeys
        guard !keys.isEmpty else { return nil }

        let weights = keys.map { key -> Double in
            let box = stats[key]?.box ?? 0
            return Double(maxBox - box) + 1
        }
        let total = weights.reduce(0, +)
        let directionRoll = randomUnit()
        let pick = randomUnit() * total

        let sortedPairs = zip(keys, weights).sorted { $0.1 > $1.1 }
        var cumulative = 0.0
        var chosen = sortedPairs[0].0
        for (key, weight) in sortedPairs {
            cumulative += weight
            if pick < cumulative {
                chosen = key
                break
            }
        }

        guard let note = noteFor(key: chosen, frets: minFretInclusive...maxFretInclusive) else { return nil }
        let direction: DrillDirection = allowedNoteNames.count > 1 && directionRoll < nameNoteProbability ? .nameNote : .findPosition
        return DrillPrompt(direction: direction, targetNote: note, string: chosen.string)
    }

    func prompt(toFind item: DrillItemKey, frets: ClosedRange<Int>) -> DrillPrompt? {
        noteFor(key: item, frets: frets).map { DrillPrompt(direction: .findPosition, targetNote: $0, string: item.string) }
    }

    private func noteFor(key: DrillItemKey, frets: ClosedRange<Int>) -> Note? {
        for fret in frets {
            if let note = instrument.note(at: key.string, fret: fret), note.name == key.noteName {
                return note
            }
        }
        return nil
    }
}
