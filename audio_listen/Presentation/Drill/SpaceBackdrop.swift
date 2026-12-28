import SwiftUI

struct SpaceBackdrop: View, Animatable {
    let strength: SpaceStrength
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
                let scene = SpaceScene.scene(strength: strength, depth: depth)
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
        let scrambled = sin(Double(index) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return scrambled - scrambled.rounded(.down)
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
    private static let cloudDriftShare = 0.03
    private static let cloudDriftsPerSecond = 0.02

    private func drawNebula(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        guard scene.nebula > 0 else { return }
        let longSide = max(size.width, size.height)
        for (index, cloud) in Self.clouds.enumerated() {
            let drift = sin((seconds * Self.cloudDriftsPerSecond + Double(index) * 0.25) * 2 * .pi) * Self.cloudDriftShare
            let center = CGPoint(x: (cloud.x + drift) * size.width, y: cloud.y * size.height)
            let reach = cloud.reach * longSide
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
    private static let slowestStarDrift = 0.0015
    private static let starDriftRange = 0.006
    private static let glintFromSize = 0.86
    private static let glintReach = 3.2
    private static let dimmestTwinkle = 0.5
    private static let starsShowFullyFromDarkness = 0.7

    private func drawStars(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        let brightness = min(1, scene.darkness / Self.starsShowFullyFromDarkness)
        for index in 0..<Int(scene.starCount.rounded(.up)) {
            let share = min(1, scene.starCount - Double(index))
            let bigness = Self.unit(index, 2)
            let radius = Self.smallestStarRadius + Self.starRadiusRange * bigness * bigness
            let drift = Self.slowestStarDrift + Self.starDriftRange * bigness
            let center = CGPoint(
                x: Self.wrapped(Self.unit(index, 0) - seconds * drift) * size.width,
                y: Self.unit(index, 1) * size.height
            )
            let twinkle = (sin((seconds * (0.3 + bigness * 0.4) + Self.unit(index, 3)) * 2 * .pi) + 1) / 2
            let opacity = share * brightness * (Self.dimmestTwinkle + (1 - Self.dimmestTwinkle) * twinkle)
            let tint = index.isMultiple(of: 7) ? Self.warmStar : index.isMultiple(of: 5) ? Self.coolStar : Self.whiteStar
            context.fill(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                with: .color(tint.color(opacity: opacity))
            )
            if bigness > Self.glintFromSize {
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
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let reach = hypot(size.width, size.height) / 2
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
        let x: Double
        let y: Double
        let radiusShare: Double
        let lit: SkyTint
        let body: SkyTint
        let shade: SkyTint
        let hasRing: Bool
        let bandCount: Int
    }

    private static let planets = [
        Planet(
            x: 0.385, y: 0.245, radiusShare: 0.042,
            lit: SkyTint(red: 1, green: 0.88, blue: 0.62),
            body: SkyTint(red: 0.9, green: 0.6, blue: 0.3),
            shade: SkyTint(red: 0.35, green: 0.18, blue: 0.16),
            hasRing: true, bandCount: 0
        ),
        Planet(
            x: 0.545, y: 0.885, radiusShare: 0.05,
            lit: SkyTint(red: 0.7, green: 1, blue: 0.95),
            body: SkyTint(red: 0.2, green: 0.65, blue: 0.8),
            shade: SkyTint(red: 0.05, green: 0.15, blue: 0.35),
            hasRing: false, bandCount: 0
        ),
        Planet(
            x: 1.02, y: 1.28, radiusShare: 0.66,
            lit: SkyTint(red: 1, green: 0.75, blue: 0.9),
            body: SkyTint(red: 0.65, green: 0.3, blue: 0.75),
            shade: SkyTint(red: 0.16, green: 0.06, blue: 0.3),
            hasRing: false, bandCount: 5
        )
    ]
    private static let planetBobPoints = 2.0
    private static let planetBobsPerSecond = 0.05
    private static let ringTilt = Angle.degrees(-18)

    private func drawPlanets(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
        let shortSide = min(size.width, size.height)
        for (index, planet) in Self.planets.enumerated() {
            let opacity = min(1, max(0, scene.planetCount - Double(index)))
            guard opacity > 0 else { continue }
            let bob = sin((seconds * Self.planetBobsPerSecond + Double(index) * 0.3) * 2 * .pi) * Self.planetBobPoints
            let center = CGPoint(x: planet.x * size.width, y: planet.y * size.height + bob)
            let radius = planet.radiusShare * shortSide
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
    private static let meteorTravel = CGVector(dx: -0.42, dy: 0.3)
    private static let meteorTailShare = 0.22
    private static let stillMeteorProgress = 0.55

    private func drawMeteors(in context: inout GraphicsContext, size: CGSize, seconds: TimeInterval) {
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
            let start = CGPoint(
                x: (0.3 + 0.85 * Self.unit(index * 31 + flight, 7)) * size.width,
                y: (-0.1 + 0.55 * Self.unit(index * 31 + flight, 8)) * size.height
            )
            let head = CGPoint(
                x: start.x + Self.meteorTravel.dx * progress * size.width,
                y: start.y + Self.meteorTravel.dy * progress * size.width
            )
            let tail = CGPoint(
                x: head.x - Self.meteorTravel.dx * Self.meteorTailShare * size.width,
                y: head.y - Self.meteorTravel.dy * Self.meteorTailShare * size.width
            )
            var streak = Path()
            streak.move(to: tail)
            streak.addLine(to: head)
            let glow = share * sin(progress * .pi)
            context.stroke(
                streak,
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0), Color.white.opacity(glow)]),
                    startPoint: tail,
                    endPoint: head
                ),
                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
            )
            context.fill(
                Path(ellipseIn: CGRect(x: head.x - 2, y: head.y - 2, width: 4, height: 4)),
                with: .color(Color.white.opacity(glow))
            )
        }
    }
}
