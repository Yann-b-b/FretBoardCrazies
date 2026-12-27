import Foundation

struct DrillInput {
    let source: NoteInputSource
    let microphonePermission: MicrophonePermissionRequesting?
    let touchSubmit: ((FretPosition) -> Void)?
    let nameNoteProbability: Double
}

struct DrillScope {
    let focusItems: Set<DrillItemKey>?
    let allowedStrings: () -> Set<Int>
    let allowedNoteNames: () -> Set<NoteName>
    let fretRange: () -> ClosedRange<Int>
}

struct DrillInputFactory {
    static let nameNoteProbabilityWhenPlaying = 0.25

    let overrides: LaunchOverrides
    let allowedStringsStore: GameAllowedStringsStore
    let allowedNoteNames: AllowedNoteNamesProviding
    let fretRangeStore: FretRangeStore

    func makeInput(mode: InputMode, instrument: Instrument) -> DrillInput {
        switch mode {
        case .tapping:
            let touch = TouchInputSource(instrument: instrument)
            return DrillInput(
                source: touch,
                microphonePermission: nil,
                touchSubmit: { touch.submit($0) },
                nameNoteProbability: 0
            )
        case .instrument:
            return DrillInput(
                source: MicNoteSource(detector: overrides.makePitchDetector()),
                microphonePermission: overrides.microphonePermission,
                touchSubmit: nil,
                nameNoteProbability: overrides.nameNoteProbability ?? Self.nameNoteProbabilityWhenPlaying
            )
        }
    }

    func makeScope(focusItems: [DrillItemKey]?, instrument: Instrument) -> DrillScope {
        if let focusItems {
            return DrillScope(
                focusItems: Set(focusItems),
                allowedStrings: { Set(1...instrument.stringCount) },
                allowedNoteNames: { Set(NoteName.allCases) },
                fretRange: { FretRange.firstTwelve.frets }
            )
        }
        let strings = UserDefaultsAllowedStringsProvider(store: allowedStringsStore, instrument: instrument)
        let names = allowedNoteNames
        let fretRangeStore = fretRangeStore
        return DrillScope(
            focusItems: nil,
            allowedStrings: { strings.allowedStrings },
            allowedNoteNames: { names.allowedNoteNames },
            fretRange: { fretRangeStore.load().frets }
        )
    }
}
