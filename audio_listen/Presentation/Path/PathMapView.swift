import SwiftUI

struct PathMapLayout {
    static let stopWidth: CGFloat = 108
    static let height: CGFloat = 150
    static let chapterLabelHeight: CGFloat = 20
    static let waveHeight: CGFloat = 12
    static let markerSize: CGFloat = 50
    static let bossMarkerSize: CGFloat = 50
    static let bossBadgeSize: CGFloat = 64
    static let starSize: CGFloat = 12

    let stageCount: Int

    var width: CGFloat { CGFloat(stageCount) * Self.stopWidth }

    func rise(ofStop index: Int) -> CGFloat {
        index.isMultiple(of: 2) ? -Self.waveHeight : Self.waveHeight
    }

    func markerCentre(_ index: Int) -> CGPoint {
        CGPoint(
            x: (CGFloat(index) + 0.5) * Self.stopWidth,
            y: Self.chapterLabelHeight + Self.waveHeight + Self.markerSize / 2 + rise(ofStop: index) + Spacing.small
        )
    }

    func trail(throughStop lastIndex: Int) -> Path {
        var path = Path()
        guard stageCount > 0, lastIndex >= 0 else { return path }
        let first = markerCentre(0)
        path.move(to: CGPoint(x: 0, y: first.y))
        path.addLine(to: first)
        let lastDrawn = min(lastIndex, stageCount - 1)
        guard lastDrawn >= 1 else { return path }
        for index in 1...lastDrawn {
            let previous = markerCentre(index - 1)
            let centre = markerCentre(index)
            let middleX = (previous.x + centre.x) / 2
            path.addCurve(to: centre, control1: CGPoint(x: middleX, y: previous.y), control2: CGPoint(x: middleX, y: centre.y))
        }
        return path
    }
}

struct PathMapView: View {
    let progress: PathProgress
    let medium: SprintMedium
    let offeredMediums: [SprintMedium]
    let instrument: Instrument
    let selectedStageIndex: Int
    let onSelect: (PathStage) -> Void
    let onChooseMedium: (SprintMedium) -> Void

    @EnvironmentObject private var notation: NotationSettings

    private static let trailWidth: CGFloat = 10
    private static let trailDash: [CGFloat] = [2, 16]
    private static let guideSize: CGFloat = 52
    private static let selectionRing: CGFloat = 3
    private static let bossBadgePoints = 12
    private static let bossBadgeDepth = 0.14
    private static let lockedBossBadgeOpacity = 0.35
    private static let doneSignAsset = "path-stage-done"
    private static let notYetDoneSignAsset = "path-stage-current"
    private static let gapBetweenGhostSigns: CGFloat = 58
    private static let ghostTapMargin: CGFloat = 4
    private static let ghostLift: CGFloat = 7
    private static let guideLiftAboveGhostSigns: CGFloat = 12

    private var layout: PathMapLayout { PathMapLayout(stageCount: progress.stages.count) }
    private var furthestIndex: Int? { progress.furthestStage?.index }

    @Environment(\.activeStyle) private var activeStyle

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    layout.trail(throughStop: progress.stages.count - 1)
                        .stroke(Palette.inkSoft, style: StrokeStyle(lineWidth: Self.trailWidth / 2, lineCap: .round, dash: Self.trailDash))
                    layout.trail(throughStop: furthestIndex ?? progress.stages.count - 1)
                        .stroke(Palette.accent, style: StrokeStyle(lineWidth: Self.trailWidth, lineCap: .round, lineJoin: .round))
                    chapterLabels
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(progress.stages) { stage in
                            stop(for: stage)
                                .frame(width: PathMapLayout.stopWidth)
                                .offset(y: layout.rise(ofStop: stage.index))
                                .id(stage.index)
                        }
                    }
                    .padding(.top, PathMapLayout.chapterLabelHeight + PathMapLayout.waveHeight + Spacing.small)
                    guide
                }
                .frame(width: layout.width, height: PathMapLayout.height, alignment: .topLeading)
                .padding(.horizontal, Spacing.large)
            }
            .onAppear {
                proxy.scrollTo(selectedStageIndex, anchor: .center)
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
                .padding(.leading, CGFloat(first.index) * PathMapLayout.stopWidth + Spacing.large)
                .padding(.top, Spacing.small)
        }
    }

    private var guide: some View {
        let standsAt = furthestIndex ?? progress.stages.count - 1
        let centre = layout.markerCentre(standsAt)
        let standsAtBoss = progress.stages.indices.contains(standsAt) && progress.stages[standsAt].kind == .boss
        let footprint = standsAtBoss ? PathMapLayout.bossBadgeSize : PathMapLayout.markerSize
        let makesRoomForGhostSigns = offeredMediums.count > 1 && standsAt == selectedStageIndex
        let stepsAsideForTheStopBehind = offeredMediums.count > 1 && standsAt - 1 == selectedStageIndex
        let side: CGFloat = stepsAsideForTheStopBehind ? 1 : -1
        return CompanionView(look: activeStyle.companion, expression: furthestIndex == nil ? .cheer : .idle)
            .frame(width: Self.guideSize, height: Self.guideSize)
            .position(x: centre.x + side * footprint * 0.8, y: centre.y + Spacing.xSmall - (makesRoomForGhostSigns ? Self.guideLiftAboveGhostSigns : 0))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func stop(for stage: PathStage) -> some View {
        let status = progress.status(of: stage)
        let isSelected = stage.index == selectedStageIndex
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
        let status = progress.status(of: stage)
        let sign = status == .complete ? Self.notYetDoneSignAsset : markerAsset(for: stage, status: status)
        return ZStack(alignment: .top) {
            SprintMediumBadge(medium: medium)
                .offset(x: PathMapLayout.markerSize / 2, y: -SprintMediumBadge.size / 4)
                .accessibilityHidden(true)
            HStack(spacing: Self.gapBetweenGhostSigns) {
                ForEach(alternatives) { alternative in
                    Button {
                        onChooseMedium(alternative)
                    } label: {
                        SprintMediumGhostSign(
                            medium: alternative,
                            signAsset: progress.stars(of: stage, in: alternative) > 0 ? Self.doneSignAsset : sign,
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
            .offset(y: starRowCentre - SprintMediumGhostSign.height / 2 - Self.ghostLift)
        }
    }

    @ViewBuilder
    private func marker(for stage: PathStage, status: PathStageStatus) -> some View {
        let picture = Image(decorative: markerAsset(for: stage, status: status))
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

    private func markerAsset(for stage: PathStage, status: PathStageStatus) -> String {
        switch status {
        case .complete: Self.doneSignAsset
        case .current: Self.notYetDoneSignAsset
        case .open: "path-stage-open"
        case .locked: "path-stage-locked"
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
