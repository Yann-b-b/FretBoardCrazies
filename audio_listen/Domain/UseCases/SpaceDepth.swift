import Foundation

enum SpaceStrength: String, CaseIterable {
    case off, quiet, medium, full

    static let standard = SpaceStrength.medium

    var title: String {
        switch self {
        case .off: "Off"
        case .quiet: "Quiet"
        case .medium: "Medium"
        case .full: "Full"
        }
    }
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

    private static let quietDarkness: [Double] = [0.45, 0.52, 0.58, 0.64, 0.69, 0.74, 0.78, 0.82, 0.86, 0.89, 0.92]
    private static let quietStars: [Double] = [8, 16, 28, 42, 58, 76, 96, 118, 142, 170, 200]

    private static let mediumDarkness: [Double] = [0.5, 0.6, 0.68, 0.75, 0.81, 0.86, 0.9, 0.93, 0.95, 0.96, 0.97]
    private static let mediumStars: [Double] = [10, 22, 40, 60, 80, 100, 120, 140, 165, 190, 220]
    private static let mediumMeteors: [Double] = [0, 0, 0, 1, 1, 2, 2, 2, 3, 4, 6]
    private static let mediumPlanets: [Double] = [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1]

    private static let fullDarkness: [Double] = [0.55, 0.66, 0.75, 0.82, 0.88, 0.92, 0.95, 0.97, 0.98, 0.99, 1]
    private static let fullStars: [Double] = [14, 30, 55, 80, 105, 130, 155, 180, 210, 240, 280]
    private static let fullMeteors: [Double] = [0, 0, 1, 2, 2, 3, 3, 4, 5, 6, 8]
    private static let fullPlanets: [Double] = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 3]
    private static let fullColourShift: [Double] = [0, 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.75, 0.9, 1]
    private static let fullNebula: [Double] = [0, 0, 0, 0, 0, 0.25, 0.4, 0.55, 0.7, 0.85, 1]
    private static let fullAurora: [Double] = [0, 0, 0, 0, 0, 0, 0, 0, 0.35, 0.7, 1]
    private static let fullWarp: [Double] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0.4, 1]

    static func scene(strength: SpaceStrength, step: Int) -> SpaceScene {
        guard step >= 1 else { return .room }
        let index = min(step, SpaceDepth.deepestStep) - 1
        switch strength {
        case .off:
            return .room
        case .quiet:
            return SpaceScene(darkness: quietDarkness[index], starCount: quietStars[index])
        case .medium:
            return SpaceScene(
                darkness: mediumDarkness[index],
                starCount: mediumStars[index],
                meteorCount: mediumMeteors[index],
                planetCount: mediumPlanets[index]
            )
        case .full:
            return SpaceScene(
                darkness: fullDarkness[index],
                starCount: fullStars[index],
                meteorCount: fullMeteors[index],
                planetCount: fullPlanets[index],
                colourShift: fullColourShift[index],
                nebula: fullNebula[index],
                aurora: fullAurora[index],
                warp: fullWarp[index]
            )
        }
    }

    static func scene(strength: SpaceStrength, depth: Double) -> SpaceScene {
        let clamped = min(max(depth, 0), Double(SpaceDepth.deepestStep))
        let shallower = scene(strength: strength, step: Int(clamped.rounded(.down)))
        let deeper = scene(strength: strength, step: Int(clamped.rounded(.up)))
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
