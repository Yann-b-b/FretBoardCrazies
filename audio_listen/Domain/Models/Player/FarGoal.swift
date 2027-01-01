import Foundation

enum FarGoalTrack: String, CaseIterable, Identifiable {
    case notes
    case days
    case blackBelts
    case path
    case nest

    var id: Self { self }

    var title: String {
        switch self {
        case .notes: "Notes played"
        case .days: "Days practised"
        case .blackBelts: "Black belts"
        case .path: "The Path"
        case .nest: "Golden feathers"
        }
    }

    func reached(in record: PlayerRecord) -> Int {
        switch self {
        case .notes: record.totalCorrect
        case .days: record.practiceDayCount
        case .blackBelts: record.blackBeltInstrumentIDs.count
        case .path: record.finishedPathInstrumentIDs.count
        case .nest: record.goldenFeatherCount
        }
    }
}

struct FarGoal: Identifiable, Equatable {
    let id: String
    let track: FarGoalTrack
    let title: String
    let detail: String
    let goal: Int

    func reached(in record: PlayerRecord) -> Int {
        min(track.reached(in: record), goal)
    }

    func isReached(in record: PlayerRecord) -> Bool {
        track.reached(in: record) >= goal
    }
}

enum FarGoals {
    static let tenThousandNotes = FarGoal(id: "ten-thousand-notes", track: .notes, title: "10,000 notes", detail: "Get 10,000 notes right", goal: 10_000)
    static let twentyFiveThousandNotes = FarGoal(id: "twenty-five-thousand-notes", track: .notes, title: "25,000 notes", detail: "Get 25,000 notes right", goal: 25_000)
    static let fiftyThousandNotes = FarGoal(id: "fifty-thousand-notes", track: .notes, title: "50,000 notes", detail: "Get 50,000 notes right", goal: 50_000)
    static let hundredThousandNotes = FarGoal(id: "hundred-thousand-notes", track: .notes, title: "100,000 notes", detail: "Get 100,000 notes right", goal: 100_000)

    static let twoHundredDays = FarGoal(id: "two-hundred-days", track: .days, title: "200 days", detail: "Practise on 200 days", goal: 200)
    static let yearOfDays = FarGoal(id: "year-of-days", track: .days, title: "365 days", detail: "Practise on 365 days", goal: 365)

    static let twoBlackBelts = FarGoal(id: "two-black-belts", track: .blackBelts, title: "2 black belts", detail: "Reach the black belt on 2 instruments", goal: 2)
    static let threeBlackBelts = FarGoal(id: "three-black-belts", track: .blackBelts, title: "3 black belts", detail: "Reach the black belt on 3 instruments", goal: 3)

    static let pathFinished = FarGoal(id: "path-finished", track: .path, title: "Path finished", detail: "Finish every stage of the Path on one instrument", goal: 1)

    static let fiftyGoldenFeathers = FarGoal(id: "fifty-golden-feathers", track: .nest, title: "50 golden feathers", detail: "Collect 50 golden feathers from gifts", goal: 50)
    static let twoHundredGoldenFeathers = FarGoal(id: "two-hundred-golden-feathers", track: .nest, title: "200 golden feathers", detail: "Collect 200 golden feathers from gifts", goal: 200)

    static let all = [
        tenThousandNotes, twentyFiveThousandNotes, fiftyThousandNotes, hundredThousandNotes,
        twoHundredDays, yearOfDays,
        twoBlackBelts, threeBlackBelts,
        pathFinished,
        fiftyGoldenFeathers, twoHundredGoldenFeathers
    ]

    static func goal(withID id: String) -> FarGoal? {
        all.first { $0.id == id }
    }

    static func reachedIDs(in record: PlayerRecord) -> Set<String> {
        Set(all.filter { $0.isReached(in: record) }.map(\.id))
    }

    static func next(on track: FarGoalTrack, in record: PlayerRecord) -> FarGoal? {
        all.first { $0.track == track && !$0.isReached(in: record) }
    }

    static func nearest(in record: PlayerRecord) -> FarGoal? {
        FarGoalTrack.allCases
            .compactMap { next(on: $0, in: record) }
            .max { fraction(of: $0, in: record) < fraction(of: $1, in: record) }
    }

    static func fraction(of goal: FarGoal, in record: PlayerRecord) -> Double {
        Double(goal.reached(in: record)) / Double(goal.goal)
    }
}
