enum Interval: Int, CaseIterable, Equatable {
    case minorThird = 3
    case majorThird = 4
    case fourth = 5
    case fifth = 7
    case octave = 12

    var semitones: Int { rawValue }

    var name: String {
        switch self {
        case .minorThird: "minor third"
        case .majorThird: "major third"
        case .fourth: "fourth"
        case .fifth: "fifth"
        case .octave: "octave"
        }
    }

    var stepsClockwiseOnTheCircleOfFifths: Int {
        let steps = semitones * CircleOfFifths.semitonesInAFifth % NoteName.allCases.count
        return steps > NoteName.allCases.count / 2 ? steps - NoteName.allCases.count : steps
    }

    var wayRoundTheCircleOfFifths: String {
        let steps = stepsClockwiseOnTheCircleOfFifths
        guard steps != 0 else { return "the same note, higher" }
        let count = abs(steps) == 1 ? "1 step" : "\(abs(steps)) steps"
        return "\(count) \(steps > 0 ? "clockwise" : "anticlockwise")"
    }
}

enum CircleOfFifths {
    static let semitonesInAFifth = 7

    static func isSpeltFlat(atStep step: Int) -> Bool {
        step > noteNames.count / 2
    }

    static func displayName(atStep step: Int, style: NotationStyle) -> String {
        isSpeltFlat(atStep: step) ? noteNames[step].displayNameSpeltFlat(style: style) : noteNames[step].displayName(style: style)
    }

    static let noteNames: [NoteName] = NoteName.allCases.indices.compactMap { step in
        NoteName(rawValue: step * semitonesInAFifth % NoteName.allCases.count)
    }
}
