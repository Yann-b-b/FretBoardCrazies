import Testing
@testable import audio_listen

struct SpaceDepthTests {
    @Test func theRoomStaysUntilAComboOfTen() {
        #expect(SpaceDepth.step(forCombo: 0) == 0)
        #expect(SpaceDepth.step(forCombo: 9) == 0)
        #expect(SpaceDepth.step(forCombo: -3) == 0)
    }

    @Test(arguments: zip([10, 25, 50, 100, 200, 300, 400, 500, 750, 1000, 2000], 1...11))
    func eachThresholdOpensItsStep(combo: Int, step: Int) {
        #expect(SpaceDepth.step(forCombo: combo) == step)
        #expect(SpaceDepth.step(forCombo: combo - 1) == step - 1)
    }

    @Test func thereAreElevenStepsAndNothingDeeper() {
        #expect(SpaceDepth.deepestStep == 11)
        #expect(SpaceDepth.step(forCombo: 1_000_000) == 11)
    }
}

struct SpaceModeTests {
    @Test func spaceModeIsOnUntilThePlayerSwitchesItOff() {
        #expect(SpaceMode.standard == .on)
        #expect(SpaceMode.standard.isOn)
        #expect(!SpaceMode.off.isOn)
    }

    @Test func theSwitchRoundTripsThroughItsSavedValue() {
        #expect(SpaceMode(rawValue: SpaceMode.on.rawValue) == .on)
        #expect(SpaceMode(rawValue: SpaceMode.off.rawValue) == .off)
        #expect(SpaceMode(isOn: true) == .on)
        #expect(SpaceMode(isOn: false) == .off)
    }

    @Test(arguments: ["quiet", "medium", "full"])
    func aStrengthSavedBeforeTheSwitchCountsAsOn(saved: String) {
        #expect(SpaceMode(rawValue: saved) == .on)
    }

    @Test func offSavedBeforeTheSwitchStaysOff() {
        #expect(SpaceMode(rawValue: "off") == .off)
    }

    @Test func anUnknownSavedValueIsNotASpaceMode() {
        #expect(SpaceMode(rawValue: "sideways") == nil)
    }
}

struct SpaceSceneTests {
    private static let steps = Array(1...SpaceDepth.deepestStep)

    @Test func stepZeroIsTheRoom() {
        #expect(SpaceScene.scene(step: 0) == .room)
    }

    @Test func theSkyDarkensAndFillsWithStarsStepByStep() {
        let scenes = Self.steps.map { SpaceScene.scene(step: $0) }
        #expect(scenes[0].starCount > 0)
        for (shallower, deeper) in zip(scenes, scenes.dropFirst()) {
            #expect(deeper.darkness > shallower.darkness)
            #expect(deeper.starCount > shallower.starCount)
            #expect(deeper.meteorCount >= shallower.meteorCount)
            #expect(deeper.planetCount >= shallower.planetCount)
        }
        #expect(scenes.allSatisfy { $0.darkness <= 1 })
        #expect(Double(SpaceScene.mostStars) == scenes[10].starCount)
    }

    @Test func theJourneyGoesFromStarsToMeteorsToPlanetsToAFinale() {
        let scenes = Self.steps.map { SpaceScene.scene(step: $0) }
        #expect(scenes[1].meteorCount == 0)
        #expect(scenes[2].meteorCount > 0)
        #expect(scenes[3].planetCount == 0)
        #expect(scenes[4].planetCount > 0)
        #expect(scenes[5].nebula > 0)
        #expect(scenes[7].aurora == 0 && scenes[7].warp == 0)
        #expect(scenes[10].aurora == 1 && scenes[10].warp == 1 && scenes[10].nebula == 1 && scenes[10].colourShift == 1)
        #expect(scenes[10].planetCount == 3)
    }

    @Test func aStepPastTheDeepestIsTheDeepest() {
        #expect(SpaceScene.scene(step: 40) == SpaceScene.scene(step: 11))
    }

    @Test func aDepthBetweenTwoStepsBlendsThem() {
        let halfway = SpaceScene.scene(depth: 2.5)
        let second = SpaceScene.scene(step: 2)
        let third = SpaceScene.scene(step: 3)
        #expect(abs(halfway.starCount - (second.starCount + third.starCount) / 2) < 1e-9)
        #expect(abs(halfway.meteorCount - 0.5) < 1e-9)
        #expect(SpaceScene.scene(depth: 3) == third)
        #expect(SpaceScene.scene(depth: 0) == .room)
        #expect(SpaceScene.scene(depth: -2) == .room)
        #expect(SpaceScene.scene(depth: 99) == SpaceScene.scene(step: 11))
    }

    @Test func fadingOutFromTheFirstStepPassesThroughAFainterSky() {
        let fading = SpaceScene.scene(depth: 0.25)
        let first = SpaceScene.scene(step: 1)
        #expect(fading.darkness > 0 && fading.darkness < first.darkness)
    }
}
