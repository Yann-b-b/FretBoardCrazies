import CoreGraphics
import Foundation
import Testing
@testable import audio_listen

struct HandednessTests {
    private static let size = CGSize(width: 600, height: 250)
    private static let tolerance: CGFloat = 0.001

    let rightHanded = FretboardGeometry(size: size, stringCount: 6, fretCount: 12)
    let leftHanded = FretboardGeometry(size: size, stringCount: 6, fretCount: 12, handedness: .left)

    @Test func geometryIsRightHandedUnlessTold() {
        #expect(rightHanded.handedness == .right)
        #expect(rightHanded.point(string: 3, fret: 0).x < rightHanded.point(string: 3, fret: 12).x)
    }

    @Test func leftHandedPointsMirrorAcrossTheWidthAndKeepTheirString() {
        for string in 1...6 {
            for fret in 0...12 {
                let right = rightHanded.point(string: string, fret: fret)
                let left = leftHanded.point(string: string, fret: fret)
                #expect(abs(left.x - (Self.size.width - right.x)) < Self.tolerance)
                #expect(left.y == right.y)
            }
        }
    }

    @Test func leftHandedOpenFretSitsAtTheRightEdge() {
        #expect(leftHanded.point(string: 6, fret: 0).x > leftHanded.point(string: 6, fret: 12).x)
        #expect(leftHanded.headEdgeX == Self.size.width)
        #expect(leftHanded.bodyEdgeX == 0)
    }

    @Test func leftHandedHitTestReturnsThePositionDrawnThere() {
        for string in 1...6 {
            for fret in 0...12 {
                let drawnAt = leftHanded.point(string: string, fret: fret)
                #expect(leftHanded.hitTest(point: drawnAt) == FretPosition(string: string, fret: fret))
            }
        }
    }

    @Test func tappingTheSameSpotGivesTheMirroredFretWhenLeftHanded() {
        let nearTheLeftEdge = CGPoint(x: 10, y: rightHanded.stringY(2))
        #expect(rightHanded.hitTest(point: nearTheLeftEdge) == FretPosition(string: 2, fret: 0))
        #expect(leftHanded.hitTest(point: nearTheLeftEdge) == FretPosition(string: 2, fret: 12))
    }

    @Test func leftHandedHitTestReturnsNilOutsideTheBoard() {
        #expect(leftHanded.hitTest(point: CGPoint(x: -10, y: 125)) == nil)
        #expect(leftHanded.hitTest(point: CGPoint(x: Self.size.width + 10, y: 125)) == nil)
    }

    @Test func leftHandedFretWiresAndStringStartsMirror() {
        for fret in 0...12 {
            #expect(abs(leftHanded.fretWireX(fret) - (Self.size.width - rightHanded.fretWireX(fret))) < Self.tolerance)
            #expect(abs(leftHanded.stringStartX(startFret: fret) - (Self.size.width - rightHanded.stringStartX(startFret: fret))) < Self.tolerance)
        }
    }

    @Test(arguments: [3, 5, 7, 9, 12])
    func leftHandedInlaysStayInsideTheirOwnFret(fret: Int) {
        let inlayX = leftHanded.point(string: 1, fret: fret).x
        #expect(inlayX > leftHanded.fretWireX(fret))
        #expect(inlayX < leftHanded.fretWireX(fret - 1))
    }

    @Test func leftHandedNutSitsBetweenTheOpenNotesAndTheFirstFret() {
        let nutX = leftHanded.fretWireX(0)
        #expect(nutX < leftHanded.point(string: 1, fret: 0).x)
        #expect(nutX > leftHanded.point(string: 1, fret: 1).x)
    }

    @Test func aShortStringStartsNearerTheBodyWhenLeftHanded() {
        let banjoShortStringStartFret = 5
        #expect(leftHanded.stringStartX(startFret: banjoShortStringStartFret) < leftHanded.stringStartX(startFret: 0))
        #expect(leftHanded.stringStartX(startFret: banjoShortStringStartFret) > leftHanded.bodyEdgeX)
    }

    @Test func storeAnswersRightHandedUntilSomethingIsSaved() throws {
        #expect(HandednessStore(defaults: try Self.emptyDefaults()).load() == .right)
    }

    @Test(arguments: Handedness.allCases)
    func storeGivesBackWhatWasSaved(handedness: Handedness) throws {
        let store = HandednessStore(defaults: try Self.emptyDefaults())
        store.save(handedness)
        #expect(store.load() == handedness)
    }

    @Test func storeWritesTheSwitchThatSettingsShows() throws {
        let defaults = try Self.emptyDefaults()
        HandednessStore(defaults: defaults).save(.left)
        #expect(defaults.bool(forKey: GameSettingsKeys.leftHanded))
    }

    private static func emptyDefaults() throws -> UserDefaults {
        let suiteName = "HandednessTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }
}
