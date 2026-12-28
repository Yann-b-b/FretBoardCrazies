import Foundation
import Testing
@testable import audio_listen

struct SpaceFlightTests {
    private static let someStars = [0, 1, 17, 120, 299]

    @Test func aTravellerStartsItsFirstFlightWhereItWasPlaced() {
        let journey = SpaceFlight.journey(crossingSeconds: 10, startingNearness: 0.25, at: 0)
        #expect(journey == SpaceJourney(flight: 0, nearness: 0.25))
    }

    @Test func aTravellerComesNearerAndMovesOutwardAsTimePasses() {
        let earlier = SpaceFlight.journey(crossingSeconds: 10, startingNearness: 0.2, at: 1)
        let later = SpaceFlight.journey(crossingSeconds: 10, startingNearness: 0.2, at: 4)
        #expect(earlier.flight == later.flight)
        #expect(later.nearness > earlier.nearness)
        #expect(later.distanceFromTheVanishingPoint > earlier.distanceFromTheVanishingPoint)
    }

    @Test func aTravellerLeavesTheVanishingPointSlowlyAndPassesTheViewerFast() {
        func distance(at seconds: Double) -> Double {
            SpaceFlight.journey(crossingSeconds: 10, startingNearness: 0, at: seconds).distanceFromTheVanishingPoint
        }
        #expect(distance(at: 0) == 0)
        #expect(distance(at: 9) - distance(at: 8) > distance(at: 2) - distance(at: 1))
        #expect(distance(at: 9.999) < 1)
    }

    @Test func aTravellerThatPassedTheViewerSetsOffAgainFromTheVanishingPoint() {
        let nextFlight = SpaceFlight.journey(crossingSeconds: 10, startingNearness: 0.5, at: 6)
        #expect(nextFlight.flight == 1)
        #expect(abs(nextFlight.nearness - 0.1) < 1e-9)
    }

    @Test(arguments: someStars)
    func aTravellerKeepsOneHeadingForAFlightAndTakesAnotherOnTheNext(star: Int) {
        let heading = SpaceFlight.heading(ofTraveller: star, onFlight: 3)
        #expect(heading == SpaceFlight.heading(ofTraveller: star, onFlight: 3))
        #expect(heading != SpaceFlight.heading(ofTraveller: star, onFlight: 4))
        #expect(heading >= 0 && heading < 2 * .pi)
    }

    @Test func starsAddedAtDeeperStepsCrossFaster() {
        let crossings = (0..<SpaceScene.mostStars).map(SpaceFlight.starCrossingSeconds(forStar:))
        #expect(crossings.first == SpaceFlight.slowestStarCrossingSeconds)
        #expect(abs(crossings[SpaceScene.mostStars - 1] - SpaceFlight.fastestStarCrossingSeconds) < 1e-9)
        for (earlier, later) in zip(crossings, crossings.dropFirst()) {
            #expect(later < earlier)
        }
    }

    @Test func aStarBeyondTheLastIsAsFastAsTheFastest() {
        #expect(abs(SpaceFlight.starCrossingSeconds(forStar: 5000) - SpaceFlight.fastestStarCrossingSeconds) < 1e-9)
    }

    @Test(arguments: someStars)
    func scatterIsTheSameEveryTimeAndStaysInsideOne(star: Int) {
        let scattered = SpaceFlight.scatter(star, 2)
        #expect(scattered == SpaceFlight.scatter(star, 2))
        #expect(scattered >= 0 && scattered < 1)
    }
}
