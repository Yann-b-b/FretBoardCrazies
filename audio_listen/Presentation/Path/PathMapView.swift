import SwiftUI

struct PathMapLayout {
    enum Stop: Identifiable, Equatable {
        case stage(PathStage)
        case bonus(PathBonusStop)

        var id: String {
            switch self {
            case .stage(let stage): "stage-\(stage.index)"
            case .bonus(let stop): stop.id
            }
        }

        var width: CGFloat {
            switch self {
            case .stage: PathMapLayout.stopWidth
            case .bonus: PathMapLayout.bonusStopWidth
            }
        }
    }

    static let stopWidth: CGFloat = 108
    static let bonusStopWidth: CGFloat = 84
    static let height: CGFloat = 150
    static let chapterLabelHeight: CGFloat = 20
    static let waveHeight: CGFloat = 12
    static let markerSize: CGFloat = 50
    static let bossMarkerSize: CGFloat = 50
    static let bossBadgeSize: CGFloat = 64
    static let bonusMarkerSize: CGFloat = 32
    static let starSize: CGFloat = 12
    static let bonusStarSize: CGFloat = 8

    let stops: [Stop]
    private let centreXs: [CGFloat]

    init(stages: [PathStage], bonus: PathBonusProgress) {
        let stops = stages.flatMap { stage in [Stop.stage(stage)] + bonus.stops(after: stage).map(Stop.bonus) }
        var leftEdge: CGFloat = 0
        var centreXs: [CGFloat] = []
        for stop in stops {
            centreXs.append(leftEdge + stop.width / 2)
            leftEdge += stop.width
        }
        self.stops = stops
        self.centreXs = centreXs
    }

    var width: CGFloat { stops.reduce(0) { $0 + $1.width } }

    func rise(of stop: Stop) -> CGFloat {
        switch stop {
        case .stage(let stage): stage.index.isMultiple(of: 2) ? -Self.waveHeight : Self.waveHeight
        case .bonus: 0
        }
    }

    func slot(ofStage index: Int) -> Int? {
        stops.firstIndex { stop in
            if case .stage(let stage) = stop { return stage.index == index }
            return false
        }
    }

    func centre(ofSlot slot: Int) -> CGPoint {
        CGPoint(
            x: centreXs[slot],
            y: Self.chapterLabelHeight + Self.waveHeight + Self.markerSize / 2 + rise(of: stops[slot]) + Spacing.small
        )
    }

    func markerCentre(ofStage index: Int) -> CGPoint? {
        slot(ofStage: index).map(centre(ofSlot:))
    }

    func leftEdge(ofStage index: Int) -> CGFloat? {
        slot(ofStage: index).map { centreXs[$0] - stops[$0].width / 2 }
    }

    func trail(throughSlot lastSlot: Int) -> Path {
        var path = Path()
        guard !stops.isEmpty, lastSlot >= 0 else { return path }
        let first = centre(ofSlot: 0)
        path.move(to: CGPoint(x: 0, y: first.y))
        path.addLine(to: first)
        let lastDrawn = min(lastSlot, stops.count - 1)
        guard lastDrawn >= 1 else { return path }
        for slot in 1...lastDrawn {
            let previous = centre(ofSlot: slot - 1)
            let centre = centre(ofSlot: slot)
            let middleX = (previous.x + centre.x) / 2
            path.addCurve(to: centre, control1: CGPoint(x: middleX, y: previous.y), control2: CGPoint(x: middleX, y: centre.y))
        }
        return path
    }
}

struct PathMapView: View {
    let progress: PathProgress
    let bonus: PathBonusProgress
    let medium: SprintMedium
    let offeredMediums: [SprintMedium]
    let earMode: PathBonusMode
    let instrument: Instrument
    let selectedStageIndex: Int
    let selectedBonusStop: PathBonusStop?
    let onSelect: (PathStage) -> Void
    let onSelectBonusStop: (PathBonusStop) -> Void
    let onChooseMedium: (SprintMedium) -> Void
    let onChooseEarMode: (PathBonusMode) -> Void

    @EnvironmentObject private var notation: NotationSettings

    private static let trailWidth: CGFloat = 10
    private static let trailDash: [CGFloat] = [2, 16]
    private static let guideSize: CGFloat = 52
    private static let selectionRing: CGFloat = 3
    private static let bossBadgePoints = 12
    private static let bossBadgeDepth = 0.14
    private static let lockedBossBadgeOpacity = 0.35
    private static let gapBetweenGhostSigns: CGFloat = 58
    private static let ghostTapMargin: CGFloat = 4
    private static let ghostLift: CGFloat = 7
    private static let guideLiftAboveGhostSigns: CGFloat = 12
    private static let bonusGhostSignOffset: CGFloat = 40

    private var layout: PathMapLayout { PathMapLayout(stages: progress.stages, bonus: bonus) }
    private var furthestIndex: Int? { progress.furthestStage?.index }
    private var furthestSlot: Int? { furthestIndex.flatMap(layout.slot(ofStage:)) }

    @Environment(\.activeStyle) private var activeStyle

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    layout.trail(throughSlot: layout.stops.count - 1)
                        .stroke(Palette.inkSoft, style: StrokeStyle(lineWidth: Self.trailWidth / 2, lineCap: .round, dash: Self.trailDash))
                    layout.trail(throughSlot: furthestSlot ?? layout.stops.count - 1)
                        .stroke(Palette.accent, style: StrokeStyle(lineWidth: Self.trailWidth, lineCap: .round, lineJoin: .round))
                    chapterLabels
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(layout.stops) { stop in
                            mapStop(stop)
                                .frame(width: stop.width)
                                .offset(y: layout.rise(of: stop))
                                .id(stop.id)
                        }
                    }
                    .padding(.top, PathMapLayout.chapterLabelHeight + PathMapLayout.waveHeight + Spacing.small)
                    guide
                }
                .frame(width: layout.width, height: PathMapLayout.height, alignment: .topLeading)
                .padding(.horizontal, Spacing.large)
            }
            .onAppear {
                proxy.scrollTo(selectedBonusStop?.id ?? PathMapLayout.Stop.stage(progress.stages[selectedStageIndex]).id, anchor: .center)
            }
        }
        .frame(height: PathMapLayout.height)
        .paperPanel()
        .clipShape(.rect(cornerRadius: Radius.panel))
    }

    private var stagesOpeningAChapter: [PathStage] {
        progress.stages.filter { $0.index == 0 || progress.stages[$0.index - 1].chapter != $0.chapter }
    }

    private var naming: PathStageNaming {
        PathStageNaming(instrument: instrument, style: notation.style, lastStageIndex: progress.stages.count - 1)
    }

    private var chapterLabels: some View {
        ForEach(stagesOpeningAChapter) { first in
            Text(first.chapter.shortTitle)
                .eyebrowStyle()
                .fixedSize()
                .padding(.leading, (layout.leftEdge(ofStage: first.index) ?? 0) + Spacing.large)
                .padding(.top, Spacing.small)
        }
    }

    private var guide: some View {
        let standsAt = furthestIndex ?? progress.stages.count - 1
        let centre = layout.markerCentre(ofStage: standsAt) ?? .zero
        let standsAtBoss = progress.stages.indices.contains(standsAt) && progress.stages[standsAt].kind == .boss
        let footprint = standsAtBoss ? PathMapLayout.bossBadgeSize : PathMapLayout.markerSize
        let aStageIsSelected = selectedBonusStop == nil
        let makesRoomForGhostSigns = offeredMediums.count > 1 && aStageIsSelected && standsAt == selectedStageIndex
        let stepsAsideForTheStopBehind = offeredMediums.count > 1 && aStageIsSelected && standsAt - 1 == selectedStageIndex
        let side: CGFloat = stepsAsideForTheStopBehind ? 1 : -1
        return CompanionView(look: activeStyle.companion, expression: furthestIndex == nil ? .cheer : .idle)
            .frame(width: Self.guideSize, height: Self.guideSize)
            .position(x: centre.x + side * footprint * 0.8, y: centre.y + Spacing.xSmall - (makesRoomForGhostSigns ? Self.guideLiftAboveGhostSigns : 0))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private func mapStop(_ stop: PathMapLayout.Stop) -> some View {
        switch stop {
        case .stage(let stage): self.stop(for: stage)
        case .bonus(let bonusStop): self.stop(for: bonusStop)
        }
    }

    private func shownMode(of stop: PathBonusStop) -> PathBonusMode {
        stop.modes.contains(earMode) ? earMode : stop.modes[0]
    }

    private func stop(for bonusStop: PathBonusStop) -> some View {
        let isOpen = progress.isComplete(bonusStop.boss)
        let isSelected = bonusStop == selectedBonusStop
        let mode = shownMode(of: bonusStop)
        let stars = bonus.stars(of: bonusStop, in: mode)
        return Button {
            onSelectBonusStop(bonusStop)
        } label: {
            VStack(spacing: 0) {
                Image(decorative: PathStageSign.asset(forBonusStopWithStars: stars, isOpen: isOpen))
                    .resizable()
                    .scaledToFit()
                    .frame(width: PathMapLayout.bonusMarkerSize, height: PathMapLayout.bonusMarkerSize)
                    .overlay(alignment: .topTrailing) {
                        PathModeBadge(bonusMode: mode)
                            .offset(x: PathModeBadge.size / 3, y: -PathModeBadge.size / 4)
                    }
                    .background {
                        if isSelected {
                            Circle()
                                .strokeBorder(Palette.accent, lineWidth: Self.selectionRing)
                                .padding(-Spacing.small)
                        }
                    }
                    .padding(.top, (PathMapLayout.markerSize - PathMapLayout.bonusMarkerSize) / 2)
                PathStarRow(earned: stars, size: PathMapLayout.bonusStarSize, isMuted: !isOpen, kind: .bonus)
                    .padding(.top, Spacing.small + Spacing.xSmall)
                Text(bonusStop.stopName)
                    .font(Typeface.eyebrow)
                    .foregroundStyle(isOpen ? Palette.ink : Palette.inkSoft)
                    .padding(.top, Spacing.hairline)
            }
            .lineLimit(1)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Self.spokenName(of: bonusStop))
        .accessibilityValue("\(isOpen ? "Open" : "Not open yet"), \(PathStarRow.spoken(stars, kind: .bonus))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .overlay(alignment: .top) {
            if isSelected, let otherMode = bonusStop.modes.first(where: { $0 != mode }) {
                Button {
                    onChooseEarMode(otherMode)
                } label: {
                    PathGhostSign(bonusMode: otherMode, isOpen: isOpen, stars: bonus.stars(of: bonusStop, in: otherMode), badgeSide: .leading)
                        .padding(Self.ghostTapMargin)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(otherMode.title)
                .accessibilityValue(PathStarRow.spoken(bonus.stars(of: bonusStop, in: otherMode), kind: .bonus))
                .accessibilityHint("Answer this stop by \(otherMode == .earBySaying ? "saying the note" : "tapping the note")")
                .offset(x: -Self.bonusGhostSignOffset, y: PathMapLayout.markerSize / 2 - PathGhostSign.signSize / 2 - Self.ghostTapMargin)
            }
        }
    }

    static func spokenName(of bonusStop: PathBonusStop) -> String {
        "\(bonusStop.title) after stage \(bonusStop.boss.number)"
    }

    private func stop(for stage: PathStage) -> some View {
        let status = progress.status(of: stage)
        let isSelected = stage.index == selectedStageIndex && selectedBonusStop == nil
        let learned = progress.learnedCounts[stage.index]
        let stars = progress.stars(of: stage, in: medium)
        let footprint = stage.kind == .boss ? PathMapLayout.bossBadgeSize : PathMapLayout.markerSize
        return Button {
            onSelect(stage)
        } label: {
            VStack(spacing: 0) {
                marker(for: stage, status: status)
                    .frame(width: footprint, height: footprint)
                    .padding(.top, (PathMapLayout.markerSize - footprint) / 2)
                    .background {
                        if isSelected {
                            Circle()
                                .strokeBorder(Palette.accent, lineWidth: Self.selectionRing)
                                .padding(-Spacing.xSmall)
                        }
                    }
                PathStarRow(earned: stars, size: PathMapLayout.starSize, isMuted: status == .locked)
                    .padding(.top, Spacing.xSmall)
                HStack(spacing: Spacing.xSmall) {
                    if stage.kind == .boss {
                        Image(systemName: "crown.fill")
                            .font(Typeface.eyebrow)
                            .foregroundStyle(status == .locked ? Palette.inkSoft : Palette.amber)
                    }
                    Text(naming.stopName(of: stage))
                        .font(Typeface.caption)
                        .foregroundStyle(status == .locked ? Palette.inkSoft : Palette.ink)
                    Text("\(learned)/\(stage.items.count)")
                        .font(Typeface.eyebrow)
                        .monospacedDigit()
                        .foregroundStyle(status == .complete ? Palette.jade : Palette.inkSoft)
                }
                .padding(.top, Spacing.hairline)
            }
            .lineLimit(1)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(naming.spokenName(of: stage))
        .accessibilityValue("\(accessibilityStatus(status, learned: learned, of: stage.items.count)), \(PathStarRow.spoken(stars))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .overlay(alignment: .top) {
            if isSelected, offeredMediums.count > 1 {
                mediumBadges(for: stage, markerHeight: (PathMapLayout.markerSize + footprint) / 2)
            }
        }
    }

    private func mediumBadges(for stage: PathStage, markerHeight: CGFloat) -> some View {
        let alternatives = offeredMediums.filter { $0 != medium }
        let starRowCentre = markerHeight + Spacing.xSmall + PathMapLayout.starSize / 2
        return ZStack(alignment: .top) {
            PathModeBadge(medium: medium)
                .offset(x: PathMapLayout.markerSize / 2, y: -PathModeBadge.size / 4)
                .accessibilityHidden(true)
            HStack(spacing: Self.gapBetweenGhostSigns) {
                ForEach(alternatives) { alternative in
                    Button {
                        onChooseMedium(alternative)
                    } label: {
                        PathGhostSign(
                            medium: alternative,
                            stageStatus: progress.status(of: stage),
                            stars: progress.stars(of: stage, in: alternative),
                            badgeSide: alternative == alternatives.first ? .leading : .trailing
                        )
                            .padding(Self.ghostTapMargin)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .padding(-Self.ghostTapMargin)
                    .accessibilityLabel(alternative.title)
                    .accessibilityValue("\(progress.stars(of: stage, in: alternative)) of \(PathStars.perSprint) stars")
                    .accessibilityHint("Sprint this stage with \(alternative.title)")
                }
            }
            .offset(y: starRowCentre - PathGhostSign.height / 2 - Self.ghostLift)
        }
    }

    @ViewBuilder
    private func marker(for stage: PathStage, status: PathStageStatus) -> some View {
        let picture = Image(decorative: PathStageSign.asset(for: status))
            .resizable()
            .scaledToFit()
        switch stage.kind {
        case .region:
            picture
        case .boss:
            ZStack {
                BossBadgeShape(points: Self.bossBadgePoints, depth: Self.bossBadgeDepth)
                    .fill(Palette.amber.opacity(status == .locked ? Self.lockedBossBadgeOpacity : 1))
                BossBadgeShape(points: Self.bossBadgePoints, depth: Self.bossBadgeDepth)
                    .stroke(Palette.paper, lineWidth: Spacing.hairline)
                picture
                    .frame(width: PathMapLayout.bossMarkerSize, height: PathMapLayout.bossMarkerSize)
            }
        }
    }

    private func accessibilityStatus(_ status: PathStageStatus, learned: Int, of total: Int) -> String {
        switch status {
        case .complete: "Learned, \(learned) of \(total)"
        case .current: "Your current stage, \(learned) of \(total) learned"
        case .open: "Open, \(learned) of \(total) learned"
        case .locked: "Not open yet"
        }
    }
}

private struct BossBadgeShape: Shape {
    let points: Int
    let depth: Double

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * (1 - depth)
        var path = Path()
        for corner in 0..<(points * 2) {
            let angle = Double(corner) * .pi / Double(points) - .pi / 2
            let radius = corner.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(x: centre.x + cos(angle) * radius, y: centre.y + sin(angle) * radius)
            if corner == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
