import SwiftUI

struct SpaceBackdrop: View, Animatable {
    var depth: Double

    static let fadeSeconds = 1.6
    private static let framesPerSecond = 30.0

    @Environment(\.ambientMotionEnabled) private var ambientMotionEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var animatableData: Double {
        get { depth }
        set { depth = newValue }
    }

    var body: some View {
        Group {
            if depth > 0 {
                let scene = SpaceScene.scene(depth: depth)
                if ambientMotionEnabled && !reduceMotion {
                    TimelineView(.animation(minimumInterval: 1 / Self.framesPerSecond)) { timeline in
                        SpaceCanvas(scene: scene, moment: .moving(seconds: timeline.date.timeIntervalSinceReferenceDate))
                    }
                } else {
                    SpaceCanvas(scene: scene, moment: .still)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

enum SpaceMoment {
    case still
    case moving(seconds: TimeInterval)

    var seconds: TimeInterval {
        switch self {
        case .still: 0
        case .moving(let seconds): seconds.truncatingRemainder(dividingBy: Self.secondsBeforeTheSkyRepeats)
        }
    }

    private static let secondsBeforeTheSkyRepeats: TimeInterval = 3600
}

private struct SkyTint {
    let red: Double
    let green: Double
    let blue: Double

    func mixed(with other: SkyTint, by share: Double) -> SkyTint {
        SkyTint(
            red: red + (other.red - red) * share,
            green: green + (other.green - green) * share,
            blue: blue + (other.blue - blue) * share
        )
    }

    func color(opacity: Double = 1) -> Color {
        Color(red: red, green: green, blue: blue, opacity: opacity)
    }
}

private struct SpaceCanvas: View {
    let scene: SpaceScene
    let moment: SpaceMoment

    private static let duskTop = SkyTint(red: 0.2, green: 0.15, blue: 0.46)
    private static let duskBottom = SkyTint(red: 0.44, green: 0.24, blue: 0.5)
    private static let nightTop = SkyTint(red: 0.02, green: 0.03, blue: 0.10)
    private static let nightBottom = SkyTint(red: 0.07, green: 0.08, blue: 0.22)
    private static let shiftedTop = SkyTint(red: 0.11, green: 0.02, blue: 0.24)
    private static let shiftedBottom = SkyTint(red: 0.02, green: 0.17, blue: 0.32)
    private static let warmStar = SkyTint(red: 1, green: 0.9, blue: 0.7)
    private static let coolStar = SkyTint(red: 0.75, green: 0.86, blue: 1)
    private static let whiteStar = SkyTint(red: 1, green: 1, blue: 1)

    var body: some View {
        Canvas { context, size in
            let seconds = moment.seconds
            drawSky(in: &context, size: size)
            drawNebula(in: &context, size: size, seconds: seconds)
            drawAurora(in: &context, size: size, seconds: seconds)
            drawStars(in: &context, size: size, seconds: seconds)
            drawWarp(in: &context, size: size, seconds: seconds)
            drawPlanets(in: &context, size: size, seconds: seconds)
            drawMeteors(in: &context, size: size, seconds: seconds)
        }
    }

    private static func unit(_ index: Int, _ salt: Int) -> Double {
        SpaceFlight.scatter(index, salt)
    }

    private static func vanishingPoint(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }

    private static func reachToTheFarthestCorner(in size: CGSize) -> Double {
        hypot(size.width, size.height) / 2
    }

    private static func point(from origin: CGPoint, heading: Double, distance: Double) -> CGPoint {
        CGPoint(x: origin.x + cos(heading) * distance, y: origin.y + sin(heading) * distance)
    }

    private static func wrapped(_ value: Double) -> Double {
        value - value.rounded(.down)
    }

    private func drawSky(in context: inout GraphicsContext, size: CGSize) {
        let top = Self.duskTop.mixed(with: Self.nightTop, by: scene.darkness).mixed(with: Self.shiftedTop, by: scene.colourShift)
        let bottom = Self.duskBottom.mixed(with: Self.nightBottom, by: scene.darkness).mixed(with: Self.shiftedBottom, by: scene.colourShift)
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .linearGradient(
                Gradient(colors: [top.color(opacity: scene.darkness), bottom.color(opacity: scene.darkness)]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )
    }

    private struct Cloud {
        let x: Double
        let y: Double
        let reach: Double
        let tint: SkyTint
    }

    private static let clouds = [
        Cloud(x: 0.18, y: 0.25, reach: 0.42, tint: SkyTint(red: 0.95, green: 0.35, blue: 0.75)),
        Cloud(x: 0.78, y: 0.2, reach: 0.48, tint: SkyTint(red: 0.2, green: 0.8, blue: 0.9)),
        Cloud(x: 0.55, y: 0.92, reach: 0.46, tint: SkyTint(red: 0.55, green: 0.35, blue: 1)),
        Cloud(x: 0.04, y: 0.9, reach: 0.36, tint: SkyTint(red: 1, green: 0.55, blue: 0.25))
    ]
    private static let cloudOpacity = 0.42
    private static let cloudSwellShare = 0.06
    private static let cloudSwellsPerSecond = 0.02

    private func drawNebula(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        guard scene.nebula > 0 else { return }
        let longSide = max(size.width, size.height)
        for (index, cloud) in Self.clouds.enumerated() {
            let swell = 1 + sin((seconds * Self.cloudSwellsPerSecond + Double(index) * 0.25) * 2 * .pi) * Self.cloudSwellShare
            let center = CGPoint(
                x: (0.5 + (cloud.x - 0.5) * swell) * size.width,
                y: (0.5 + (cloud.y - 0.5) * swell) * size.height
            )
            let reach = cloud.reach * longSide * swell
            context.fill(
                Path(ellipseIn: CGRect(x: center.x - reach, y: center.y - reach, width: reach * 2, height: reach * 2)),
                with: .radialGradient(
                    Gradient(colors: [cloud.tint.color(opacity: Self.cloudOpacity * scene.nebula), cloud.tint.color(opacity: 0)]),
                    center: center,
                    startRadius: 0,
                    endRadius: reach
                )
            )
        }
    }

    private static let ribbonCount = 3
    private static let ribbonSamples = 24
    private static let ribbonOpacity = 0.2
    private static let ribbonColors = [
        Color(red: 0.3, green: 1, blue: 0.6),
        Color(red: 0.3, green: 0.85, blue: 1),
        Color(red: 0.75, green: 0.45, blue: 1)
    ]

    private func drawAurora(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        guard scene.aurora > 0 else { return }
        for ribbon in 0..<Self.ribbonCount {
            let depth = size.height * (0.1 + 0.05 * Double(ribbon))
            let swell = size.height * 0.035
            for hangsFromTop in [true, false] {
                var path = Path()
                let edge = hangsFromTop ? 0 : size.height
                path.move(to: CGPoint(x: 0, y: edge))
                for sample in 0...Self.ribbonSamples {
                    let along = Double(sample) / Double(Self.ribbonSamples)
                    let wave = sin((along * (1.5 + Double(ribbon)) + seconds * 0.05 * Double(ribbon + 1) + (hangsFromTop ? 0 : 0.37)) * 2 * .pi)
                    let reach = depth + swell * wave
                    path.addLine(to: CGPoint(x: along * size.width, y: hangsFromTop ? reach : size.height - reach))
                }
                path.addLine(to: CGPoint(x: size.width, y: edge))
                path.closeSubpath()
                let color = Self.ribbonColors[ribbon % Self.ribbonColors.count]
                context.fill(
                    path,
                    with: .linearGradient(
                        Gradient(colors: [color.opacity(0), color.opacity(Self.ribbonOpacity * scene.aurora)]),
                        startPoint: CGPoint(x: 0, y: edge),
                        endPoint: CGPoint(x: 0, y: hangsFromTop ? depth + swell : size.height - depth - swell)
                    )
                )
            }
        }
    }

    private static let smallestStarRadius = 0.6
    private static let starRadiusRange = 1.5
    private static let starSizeAtTheVanishingPoint = 0.35
    private static let starGrowthOnTheWay = 1.4
    private static let starsFadeInUntilNearness = 0.25
    private static let starTrailSeconds = 0.12
    private static let starTrailOpacity = 0.55
    private static let glintFromSize = 0.86
    private static let glintFromNearness = 0.5
    private static let glintReach = 3.2
    private static let dimmestTwinkle = 0.5
    private static let starsShowFullyFromDarkness = 0.7
    private static let startingNearnessSalt = 0
    private static let bignessSalt = 2
    private static let twinkleSalt = 3

    private func drawStars(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        let brightness = min(1, scene.darkness / Self.starsShowFullyFromDarkness)
        let vanishingPoint = Self.vanishingPoint(in: size)
        let reach = Self.reachToTheFarthestCorner(in: size)
        for index in 0..<Int(scene.starCount.rounded(.up)) {
            let share = min(1, scene.starCount - Double(index))
            let crossingSeconds = SpaceFlight.starCrossingSeconds(forStar: index)
            let journey = SpaceFlight.journey(
                crossingSeconds: crossingSeconds,
                startingNearness: Self.unit(index, Self.startingNearnessSalt),
                at: seconds
            )
            let heading = SpaceFlight.heading(ofTraveller: index, onFlight: journey.flight)
            let center = Self.point(from: vanishingPoint, heading: heading, distance: journey.distanceFromTheVanishingPoint * reach)
            let bigness = Self.unit(index, Self.bignessSalt)
            let radius = (Self.smallestStarRadius + Self.starRadiusRange * bigness * bigness)
                * (Self.starSizeAtTheVanishingPoint + Self.starGrowthOnTheWay * journey.nearness)
            let twinkle = (sin((seconds * (0.3 + bigness * 0.4) + Self.unit(index, Self.twinkleSalt)) * 2 * .pi) + 1) / 2
            let opacity = share * brightness
                * min(1, journey.nearness / Self.starsFadeInUntilNearness)
                * (Self.dimmestTwinkle + (1 - Self.dimmestTwinkle) * twinkle)
            let tint = index.isMultiple(of: 7) ? Self.warmStar : index.isMultiple(of: 5) ? Self.coolStar : Self.whiteStar
            let nearnessATrailAgo = max(0, journey.nearness - Self.starTrailSeconds / crossingSeconds)
            let trailLength = (journey.distanceFromTheVanishingPoint - SpaceFlight.distanceFromTheVanishingPoint(atNearness: nearnessATrailAgo)) * reach
            if trailLength > radius {
                var trail = Path()
                trail.move(to: Self.point(from: center, heading: heading, distance: -trailLength))
                trail.addLine(to: center)
                context.stroke(
                    trail,
                    with: .color(tint.color(opacity: opacity * Self.starTrailOpacity)),
                    style: StrokeStyle(lineWidth: radius * 1.2, lineCap: .round)
                )
            }
            context.fill(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                with: .color(tint.color(opacity: opacity))
            )
            if bigness > Self.glintFromSize && journey.nearness > Self.glintFromNearness {
                context.fill(Self.glint(center: center, reach: radius * Self.glintReach), with: .color(tint.color(opacity: opacity * 0.8)))
            }
        }
    }

    private static func glint(center: CGPoint, reach: Double) -> Path {
        let waist = reach * 0.16
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: center.y - reach))
        path.addLine(to: CGPoint(x: center.x + waist, y: center.y - waist))
        path.addLine(to: CGPoint(x: center.x + reach, y: center.y))
        path.addLine(to: CGPoint(x: center.x + waist, y: center.y + waist))
        path.addLine(to: CGPoint(x: center.x, y: center.y + reach))
        path.addLine(to: CGPoint(x: center.x - waist, y: center.y + waist))
        path.addLine(to: CGPoint(x: center.x - reach, y: center.y))
        path.addLine(to: CGPoint(x: center.x - waist, y: center.y - waist))
        path.closeSubpath()
        return path
    }

    private static let mostWarpStreaks = 56.0
    private static let warpSecondsPerStreak = 1.4
    private static let warpStreakShare = 0.16

    private func drawWarp(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        guard scene.warp > 0 else { return }
        let center = Self.vanishingPoint(in: size)
        let reach = Self.reachToTheFarthestCorner(in: size)
        for index in 0..<Int((Self.mostWarpStreaks * scene.warp).rounded(.up)) {
            let angle = Self.unit(index, 9) * 2 * .pi
            let progress = Self.wrapped(seconds / Self.warpSecondsPerStreak + Self.unit(index, 10))
            let far = progress * progress * reach
            let near = far * (1 - Self.warpStreakShare)
            var streak = Path()
            streak.move(to: CGPoint(x: center.x + cos(angle) * near, y: center.y + sin(angle) * near))
            streak.addLine(to: CGPoint(x: center.x + cos(angle) * far, y: center.y + sin(angle) * far))
            let tint = index.isMultiple(of: 3) ? Self.coolStar : Self.whiteStar
            context.stroke(
                streak,
                with: .color(tint.color(opacity: 0.55 * scene.warp * progress)),
                style: StrokeStyle(lineWidth: 1 + progress, lineCap: .round)
            )
        }
    }

    private struct Planet {
        let firstHeading: Double
        let startingNearness: Double
        let crossingSeconds: Double
        let radiusShareOnArrival: Double
        let lit: SkyTint
        let body: SkyTint
        let shade: SkyTint
        let hasRing: Bool
        let bandCount: Int
    }

    private static let planets = [
        Planet(
            firstHeading: -2.41, startingNearness: 0.565, crossingSeconds: 38, radiusShareOnArrival: 0.22,
            lit: SkyTint(red: 1, green: 0.88, blue: 0.62),
            body: SkyTint(red: 0.9, green: 0.6, blue: 0.3),
            shade: SkyTint(red: 0.35, green: 0.18, blue: 0.16),
            hasRing: true, bandCount: 0
        ),
        Planet(
            firstHeading: 0.75, startingNearness: 0.66, crossingSeconds: 47, radiusShareOnArrival: 0.3,
            lit: SkyTint(red: 0.7, green: 1, blue: 0.95),
            body: SkyTint(red: 0.2, green: 0.65, blue: 0.8),
            shade: SkyTint(red: 0.05, green: 0.15, blue: 0.35),
            hasRing: false, bandCount: 0
        ),
        Planet(
            firstHeading: 0.5, startingNearness: 0.86, crossingSeconds: 61, radiusShareOnArrival: 0.9,
            lit: SkyTint(red: 1, green: 0.75, blue: 0.9),
            body: SkyTint(red: 0.65, green: 0.3, blue: 0.75),
            shade: SkyTint(red: 0.16, green: 0.06, blue: 0.3),
            hasRing: false, bandCount: 5
        )
    ]
    private static let headingTurnBetweenPlanetFlights = 2.4
    private static let planetRadiusShareAtTheVanishingPoint = 0.006
    private static let planetDistanceShareAtTheVanishingPoint = 0.08
    private static let planetDistanceShareOnArrival = 1.5
    private static let planetsFadeInUntilNearness = 0.15
    private static let ringTilt = Angle.degrees(-18)

    private func drawPlanets(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        let shortSide = min(size.width, size.height)
        let vanishingPoint = Self.vanishingPoint(in: size)
        let reach = Self.reachToTheFarthestCorner(in: size)
        for (index, planet) in Self.planets.enumerated() {
            let journey = SpaceFlight.journey(crossingSeconds: planet.crossingSeconds, startingNearness: planet.startingNearness, at: seconds)
            let opacity = min(1, max(0, scene.planetCount - Double(index))) * min(1, journey.nearness / Self.planetsFadeInUntilNearness)
            guard opacity > 0 else { continue }
            let growth = journey.nearness * journey.nearness * journey.nearness
            let center = Self.point(
                from: vanishingPoint,
                heading: planet.firstHeading + Double(journey.flight) * Self.headingTurnBetweenPlanetFlights,
                distance: (Self.planetDistanceShareAtTheVanishingPoint + Self.planetDistanceShareOnArrival * growth) * reach
            )
            let radius = (Self.planetRadiusShareAtTheVanishingPoint + planet.radiusShareOnArrival * growth) * shortSide
            var layer = context
            layer.opacity = opacity
            if planet.hasRing {
                Self.strokeRing(in: layer, center: center, radius: radius, frontHalfOnly: false)
            }
            let disc = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            layer.fill(
                disc,
                with: .radialGradient(
                    Gradient(colors: [planet.lit.color(), planet.body.color(), planet.shade.color()]),
                    center: CGPoint(x: center.x - radius * 0.4, y: center.y - radius * 0.4),
                    startRadius: 0,
                    endRadius: radius * 1.6
                )
            )
            if planet.bandCount > 0 {
                var banded = layer
                banded.clip(to: disc)
                for band in 0..<planet.bandCount {
                    let top = center.y - radius + radius * 0.12 * Double(band * 2 + 1)
                    banded.fill(
                        Path(CGRect(x: center.x - radius, y: top, width: radius * 2, height: radius * 0.07)),
                        with: .color(planet.lit.color(opacity: 0.22))
                    )
                }
            }
            if planet.hasRing {
                Self.strokeRing(in: layer, center: center, radius: radius, frontHalfOnly: true)
            }
        }
    }

    private static func strokeRing(in context: GraphicsContext, center: CGPoint, radius: Double, frontHalfOnly: Bool) {
        var ring = context
        ring.translateBy(x: center.x, y: center.y)
        ring.rotate(by: ringTilt)
        let outline = Path(ellipseIn: CGRect(x: -radius * 1.9, y: -radius * 0.45, width: radius * 3.8, height: radius * 0.9))
        ring.stroke(
            frontHalfOnly ? outline.trimmedPath(from: 0, to: 0.5) : outline,
            with: .color(Color(red: 1, green: 0.92, blue: 0.75, opacity: 0.85)),
            lineWidth: max(1.5, radius * 0.16)
        )
    }

    private static let meteorFlightSeconds = 0.9
    private static let shortestMeteorWait = 2.5
    private static let meteorWaitRange = 4.0
    private static let nearestMeteorStartShare = 0.12
    private static let meteorStartShareRange = 0.25
    private static let meteorEndShare = 1.15
    private static let meteorTailShare = 0.16
    private static let meteorsFadeInUntilProgress = 0.25
    private static let stillMeteorProgress = 0.55

    private func drawMeteors(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        let vanishingPoint = Self.vanishingPoint(in: size)
        let reach = Self.reachToTheFarthestCorner(in: size)
        for index in 0..<Int(scene.meteorCount.rounded(.up)) {
            let share = min(1, scene.meteorCount - Double(index))
            let wait = Self.shortestMeteorWait + Self.meteorWaitRange * Self.unit(index, 5)
            let clock = seconds + Self.unit(index, 6) * wait
            let flight = Int((clock / wait).rounded(.down))
            let progress: Double
            switch moment {
            case .still: progress = Self.stillMeteorProgress
            case .moving: progress = (clock - Double(flight) * wait) / Self.meteorFlightSeconds
            }
            guard progress < 1 else { continue }
            let heading = Self.unit(index * 31 + flight, 7) * 2 * .pi
            let startShare = Self.nearestMeteorStartShare + Self.meteorStartShareRange * Self.unit(index * 31 + flight, 8)
            let headShare = startShare + (Self.meteorEndShare - startShare) * progress * progress
            let tailShare = max(startShare, headShare - Self.meteorTailShare * (0.3 + progress))
            let head = Self.point(from: vanishingPoint, heading: heading, distance: headShare * reach)
            let tail = Self.point(from: vanishingPoint, heading: heading, distance: tailShare * reach)
            var streak = Path()
            streak.move(to: tail)
            streak.addLine(to: head)
            let glow = share * min(1, progress / Self.meteorsFadeInUntilProgress)
            let headRadius = 1.5 + 2 * progress
            context.stroke(
                streak,
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0), Color.white.opacity(glow)]),
                    startPoint: tail,
                    endPoint: head
                ),
                style: StrokeStyle(lineWidth: headRadius * 1.2, lineCap: .round)
            )
            context.fill(
                Path(ellipseIn: CGRect(x: head.x - headRadius, y: head.y - headRadius, width: headRadius * 2, height: headRadius * 2)),
                with: .color(Color.white.opacity(glow))
            )
        }
    }
}
