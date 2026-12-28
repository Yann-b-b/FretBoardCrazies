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

struct SpaceSceneTests {
    private static let steps = Array(1...SpaceDepth.deepestStep)
    private static let strengthsThatDraw: [SpaceStrength] = [.quiet, .medium, .full]

    @Test func mediumIsTheStandardStrength() {
        #expect(SpaceStrength.standard == .medium)
        #expect(SpaceStrength(rawValue: "medium") == .medium)
        #expect(SpaceStrength.allCases.map(\.title) == ["Off", "Quiet", "Medium", "Full"])
    }

    @Test(arguments: SpaceStrength.allCases)
    func stepZeroIsTheRoom(strength: SpaceStrength) {
        #expect(SpaceScene.scene(strength: strength, step: 0) == .room)
    }

    @Test(arguments: steps)
    func offNeverLeavesTheRoom(step: Int) {
        #expect(SpaceScene.scene(strength: .off, step: step) == .room)
    }

    @Test(arguments: strengthsThatDraw)
    func theSkyDarkensAndFillsWithStarsStepByStep(strength: SpaceStrength) {
        let scenes = Self.steps.map { SpaceScene.scene(strength: strength, step: $0) }
        #expect(scenes[0].starCount > 0)
        for (shallower, deeper) in zip(scenes, scenes.dropFirst()) {
            #expect(deeper.darkness > shallower.darkness)
            #expect(deeper.starCount > shallower.starCount)
            #expect(deeper.meteorCount >= shallower.meteorCount)
            #expect(deeper.planetCount >= shallower.planetCount)
        }
        #expect(scenes.allSatisfy { $0.darkness <= 1 })
    }

    @Test(arguments: steps)
    func quietIsAStarFieldOnly(step: Int) {
        let scene = SpaceScene.scene(strength: .quiet, step: step)
        #expect(scene == SpaceScene(darkness: scene.darkness, starCount: scene.starCount))
    }

    @Test func mediumAddsMeteorsThenOneDistantPlanetAndNothingElse() {
        let scenes = Self.steps.map { SpaceScene.scene(strength: .medium, step: $0) }
        #expect(scenes[2].meteorCount == 0)
        #expect(scenes[3].meteorCount == 1)
        #expect(scenes[6].planetCount == 0)
        #expect(scenes[7].planetCount == 1)
        #expect(scenes[10].planetCount == 1)
        #expect(scenes.allSatisfy { $0.colourShift == 0 && $0.nebula == 0 && $0.aurora == 0 && $0.warp == 0 })
    }

    @Test func fullGoesFromStarsToMeteorsToPlanetsToAFinale() {
        let scenes = Self.steps.map { SpaceScene.scene(strength: .full, step: $0) }
        #expect(scenes[1].meteorCount == 0)
        #expect(scenes[2].meteorCount > 0)
        #expect(scenes[3].planetCount == 0)
        #expect(scenes[4].planetCount > 0)
        #expect(scenes[5].nebula > 0)
        #expect(scenes[7].aurora == 0 && scenes[7].warp == 0)
        #expect(scenes[10].aurora == 1 && scenes[10].warp == 1 && scenes[10].nebula == 1 && scenes[10].colourShift == 1)
        #expect(scenes[10].planetCount == 3)
    }

    @Test(arguments: steps)
    func eachStrengthIsAtLeastAsBusyAsTheOneBelow(step: Int) {
        let quiet = SpaceScene.scene(strength: .quiet, step: step)
        let medium = SpaceScene.scene(strength: .medium, step: step)
        let full = SpaceScene.scene(strength: .full, step: step)
        #expect(medium.starCount >= quiet.starCount && full.starCount >= medium.starCount)
        #expect(full.meteorCount >= medium.meteorCount && full.planetCount >= medium.planetCount)
    }

    @Test func aStepPastTheDeepestIsTheDeepest() {
        #expect(SpaceScene.scene(strength: .full, step: 40) == SpaceScene.scene(strength: .full, step: 11))
    }

    @Test func aDepthBetweenTwoStepsBlendsThem() {
        let halfway = SpaceScene.scene(strength: .medium, depth: 3.5)
        let third = SpaceScene.scene(strength: .medium, step: 3)
        let fourth = SpaceScene.scene(strength: .medium, step: 4)
        #expect(abs(halfway.starCount - (third.starCount + fourth.starCount) / 2) < 1e-9)
        #expect(abs(halfway.meteorCount - 0.5) < 1e-9)
        #expect(SpaceScene.scene(strength: .medium, depth: 4) == fourth)
        #expect(SpaceScene.scene(strength: .medium, depth: 0) == .room)
        #expect(SpaceScene.scene(strength: .medium, depth: -2) == .room)
        #expect(SpaceScene.scene(strength: .medium, depth: 99) == SpaceScene.scene(strength: .medium, step: 11))
    }

    @Test func fadingOutFromTheFirstStepPassesThroughAFainterSky() {
        let fading = SpaceScene.scene(strength: .quiet, depth: 0.25)
        let first = SpaceScene.scene(strength: .quiet, step: 1)
        #expect(fading.darkness > 0 && fading.darkness < first.darkness)
    }
}
