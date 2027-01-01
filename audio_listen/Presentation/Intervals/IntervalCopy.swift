extension Interval {
    var whatItIsFor: String {
        switch self {
        case .octave: "The same note, higher: the way to find any note somewhere else."
        case .fifth: "Root plus fifth is a power chord."
        case .majorThird: "The note that makes a chord major."
        case .minorThird: "One fret under the major third: it makes a chord minor."
        case .fourth: "The gap between most strings, and a fifth turned upside down."
        }
    }
}

extension IntervalShape {
    var inWords: String {
        "\(stringsInWords), \(fretsInWords)"
    }

    private var stringsInWords: String {
        switch stringsTowardTheFirst {
        case 0: "same string"
        case 1: "next string"
        case -1: "previous string"
        case let count where count > 1: "\(count) strings over"
        default: "\(-stringsTowardTheFirst) strings back"
        }
    }

    private var fretsInWords: String {
        switch fretsUp {
        case 0: "same fret"
        case 1: "1 fret up"
        case -1: "1 fret back"
        case let count where count > 1: "\(count) frets up"
        default: "\(-fretsUp) frets back"
        }
    }
}
