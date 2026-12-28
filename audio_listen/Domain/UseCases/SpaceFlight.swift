import Foundation

struct SpaceJourney: Equatable {
    let flight: Int
    let nearness: Double

    var distanceFromTheVanishingPoint: Double { SpaceFlight.distanceFromTheVanishingPoint(atNearness: nearness) }
}

enum SpaceFlight {
    static let slowestStarCrossingSeconds = 14.0
    static let fastestStarCrossingSeconds = 2.4

    private static let perspectivePower = 1.5
    private static let headingSalt = 11
    private static let travellersPerFlightScramble = 31

    static func scatter(_ index: Int, _ salt: Int) -> Double {
        let scrambled = sin(Double(index) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return scrambled - scrambled.rounded(.down)
    }

    static func distanceFromTheVanishingPoint(atNearness nearness: Double) -> Double {
        pow(nearness, perspectivePower)
    }

    static func starCrossingSeconds(forStar index: Int) -> Double {
        let slowestRate = 1 / slowestStarCrossingSeconds
        let fastestRate = 1 / fastestStarCrossingSeconds
        let shareOfTheWayToTheFastest = min(1, max(0, Double(index) / Double(SpaceScene.mostStars - 1)))
        return 1 / (slowestRate + (fastestRate - slowestRate) * shareOfTheWayToTheFastest)
    }

    static func journey(crossingSeconds: Double, startingNearness: Double, at seconds: Double) -> SpaceJourney {
        let travelled = seconds / crossingSeconds + startingNearness
        let flight = travelled.rounded(.down)
        return SpaceJourney(flight: Int(flight), nearness: travelled - flight)
    }

    static func heading(ofTraveller index: Int, onFlight flight: Int) -> Double {
        scatter(index * travellersPerFlightScramble + flight, headingSalt) * 2 * .pi
    }
}
