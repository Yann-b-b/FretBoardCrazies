import Foundation

enum SpaceMode: RawRepresentable, Equatable {
    case off, on

    static let standard = SpaceMode.on
    private static let strengthsSavedBeforeTheSwitch = ["quiet", "medium", "full"]

    init(isOn: Bool) {
        self = isOn ? .on : .off
    }

    init?(rawValue: String) {
        switch rawValue {
        case "off": self = .off
        case "on": self = .on
        case let saved where Self.strengthsSavedBeforeTheSwitch.contains(saved): self = .on
        default: return nil
        }
    }

    var rawValue: String {
        switch self {
        case .off: "off"
        case .on: "on"
        }
    }

    var isOn: Bool { self == .on }
}

enum SpaceDepth {
    static let comboAtEachStep = [10, 25, 50, 100, 200, 300, 400, 500, 750, 1000, 2000]

    static var deepestStep: Int { comboAtEachStep.count }

    static func step(forCombo combo: Int) -> Int {
        comboAtEachStep.count { combo >= $0 }
    }
}

struct SpaceScene: Equatable {
    var darkness = 0.0
    var starCount = 0.0
    var meteorCount = 0.0
    var planetCount = 0.0
    var colourShift = 0.0
    var nebula = 0.0
    var aurora = 0.0
    var warp = 0.0

    static let room = SpaceScene()

    private static let darknessAtEachStep: [Double] = [0.62, 0.7, 0.77, 0.83, 0.88, 0.92, 0.95, 0.97, 0.98, 0.99, 1]
    private static let starsAtEachStep: [Double] = [30, 50, 75, 100, 125, 150, 175, 200, 230, 260, 300]
    private static let meteorsAtEachStep: [Double] = [0, 0, 1, 2, 2, 3, 3, 4, 5, 6, 8]
    private static let planetsAtEachStep: [Double] = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 3]
    private static let colourShiftAtEachStep: [Double] = [0, 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.75, 0.9, 1]
    private static let nebulaAtEachStep: [Double] = [0, 0, 0, 0, 0, 0.25, 0.4, 0.55, 0.7, 0.85, 1]
    private static let auroraAtEachStep: [Double] = [0, 0, 0, 0, 0, 0, 0, 0, 0.35, 0.7, 1]
    private static let warpAtEachStep: [Double] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0.4, 1]

    static var mostStars: Int { Int(starsAtEachStep[SpaceDepth.deepestStep - 1]) }

    static func scene(step: Int) -> SpaceScene {
        guard step >= 1 else { return .room }
        let index = min(step, SpaceDepth.deepestStep) - 1
        return SpaceScene(
            darkness: darknessAtEachStep[index],
            starCount: starsAtEachStep[index],
            meteorCount: meteorsAtEachStep[index],
            planetCount: planetsAtEachStep[index],
            colourShift: colourShiftAtEachStep[index],
            nebula: nebulaAtEachStep[index],
            aurora: auroraAtEachStep[index],
            warp: warpAtEachStep[index]
        )
    }

    static func scene(depth: Double) -> SpaceScene {
        let clamped = min(max(depth, 0), Double(SpaceDepth.deepestStep))
        let shallower = scene(step: Int(clamped.rounded(.down)))
        let deeper = scene(step: Int(clamped.rounded(.up)))
        return shallower.blended(towards: deeper, by: clamped - clamped.rounded(.down))
    }

    func blended(towards other: SpaceScene, by share: Double) -> SpaceScene {
        func mix(_ value: KeyPath<SpaceScene, Double>) -> Double {
            self[keyPath: value] + (other[keyPath: value] - self[keyPath: value]) * share
        }
        return SpaceScene(
            darkness: mix(\.darkness),
            starCount: mix(\.starCount),
            meteorCount: mix(\.meteorCount),
            planetCount: mix(\.planetCount),
            colourShift: mix(\.colourShift),
            nebula: mix(\.nebula),
            aurora: mix(\.aurora),
            warp: mix(\.warp)
        )
    }
}
