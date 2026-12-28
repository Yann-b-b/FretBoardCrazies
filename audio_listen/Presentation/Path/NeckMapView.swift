import SwiftUI

struct NeckMapView: View {
    let progress: PathProgress
    let instrument: Instrument
    let selectedStageIndex: Int
    var colourOfLearnedNote: (DrillItemKey) -> Color? = { _ in nil }
    let onSelect: (PathStage) -> Void

    @EnvironmentObject private var notation: NotationSettings
    @Environment(\.handedness) private var handedness

    private enum Style {
        static let tallestDot: CGFloat = 22
        static let dotShareOfRow: CGFloat = 0.9
        static let dotWidthToHeight: CGFloat = 1.55
        static let dotShareOfCell: CGFloat = 0.94
        static let nameShareOfDot: CGFloat = 0.62
        static let nameFitScale = 0.6
        static let dotRing: CGFloat = 1.5
        static let fogOpacity = 0.8
        static let fogBlur: CGFloat = 3
        static let fogCorner: CGFloat = 8
        static let outlineCorner: CGFloat = 9
        static let outlineWidth: CGFloat = 2.5
        static let currentDash: [CGFloat] = [5, 4]
        static let tabBorder: CGFloat = 1.5
    }

    private static let inset: CGFloat = 6
    private static let legendStripHeight: CGFloat = 18

    var body: some View {
        GeometryReader { panel in
            let layout = NeckMapLayout(
                instrument: instrument,
                stages: progress.stages,
                handedness: handedness,
                size: CGSize(width: panel.size.width - 2 * Self.inset, height: panel.size.height - 2 * Self.inset - Self.legendStripHeight)
            )
            HStack(alignment: .top, spacing: NeckMapLayout.sectionGap) {
                if handedness == .right {
                    boardOverLegend(layout)
                    bossTabs(layout)
                } else {
                    bossTabs(layout)
                    boardOverLegend(layout)
                }
            }
            .padding(Self.inset)
        }
        .frame(height: PathMapLayout.height)
        .paperPanel()
        .clipShape(.rect(cornerRadius: Radius.panel))
        .accessibilityIdentifier("path-neck-map")
    }

    private var naming: PathStageNaming {
        PathStageNaming(instrument: instrument, style: notation.style, lastStageIndex: progress.stages.count - 1)
    }

    private var selectedStage: PathStage? {
        progress.stages.indices.contains(selectedStageIndex) ? progress.stages[selectedStageIndex] : nil
    }

    private func boardOverLegend(_ layout: NeckMapLayout) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            board(layout)
            HStack(spacing: Spacing.small) {
                Text("Finished notes by answer speed")
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                Spacer(minLength: 0)
                PaceLegend()
            }
            .padding(.horizontal, Spacing.small)
            .frame(width: layout.boardSize.width, height: Self.legendStripHeight, alignment: .bottom)
        }
    }

    private func board(_ layout: NeckMapLayout) -> some View {
        ZStack(alignment: .topLeading) {
            FretboardView(minHeight: layout.boardSize.height, instrument: instrument, fretCount: NeckMapLayout.lastFret)
                .accessibilityHidden(true)
            fog(over: layout)
            ForEach(layout.cells) { cell in
                cellButton(cell, in: layout)
            }
            if let current = progress.currentStage, current.index != selectedStageIndex {
                outlines(of: current, in: layout, colour: Palette.gold, dash: Style.currentDash)
            }
            if let selectedStage {
                outlines(of: selectedStage, in: layout, colour: Palette.accent, dash: [])
            }
        }
        .frame(width: layout.boardSize.width, height: layout.boardSize.height)
    }

    private func fog(over layout: NeckMapLayout) -> some View {
        let fogged = layout.cells
            .filter { progress.neckState(of: progress.stages[$0.stageIndex]) == .fogged }
            .map(layout.frame(of:))
        return Canvas { context, _ in
            for frame in fogged {
                context.fill(Path(roundedRect: frame, cornerRadius: Style.fogCorner), with: .color(Palette.fog.opacity(Style.fogOpacity)))
            }
        }
        .blur(radius: Style.fogBlur)
        .clipShape(.rect(cornerRadius: Radius.fretboard))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func outlines(of stage: PathStage, in layout: NeckMapLayout, colour: Color, dash: [CGFloat]) -> some View {
        let outlines = layout.outlines(of: stage)
        return ForEach(outlines.indices, id: \.self) { index in
            RoundedRectangle(cornerRadius: Style.outlineCorner)
                .strokeBorder(colour, style: StrokeStyle(lineWidth: Style.outlineWidth, dash: dash))
                .frame(width: outlines[index].width, height: outlines[index].height)
                .position(x: outlines[index].midX, y: outlines[index].midY)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func cellButton(_ cell: NeckMapLayout.Cell, in layout: NeckMapLayout) -> some View {
        let stage = progress.stages[cell.stageIndex]
        let state = progress.neckState(of: stage)
        let frame = layout.frame(of: cell)
        let isSelected = stage.index == selectedStageIndex
        return Button {
            onSelect(stage)
        } label: {
            noteDot(cell, state: state, in: layout)
                .frame(width: frame.width, height: frame.height)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityHidden(layout.anchor(of: stage) != cell)
        .accessibilityLabel(naming.spokenName(of: stage))
        .accessibilityValue(spokenState(state, of: stage))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .position(x: frame.midX, y: frame.midY)
    }

    @ViewBuilder
    private func noteDot(_ cell: NeckMapLayout.Cell, state: NeckRegionState, in layout: NeckMapLayout) -> some View {
        let height = min(Style.tallestDot, layout.rowHeight * Style.dotShareOfRow)
        let width = min(height * Style.dotWidthToHeight, layout.cellWidth * Style.dotShareOfCell)
        switch state {
        case .fogged:
            Color.clear
        case .lit, .open:
            Text(cell.item.noteName.displayName(style: notation.style))
                .font(.system(size: height * Style.nameShareOfDot, weight: .heavy, design: .rounded))
                .foregroundStyle(nameInk(cell, state: state))
                .lineLimit(1)
                .minimumScaleFactor(Style.nameFitScale)
                .padding(.horizontal, Spacing.hairline)
                .frame(width: width, height: height)
                .background(dotFill(cell, state: state), in: .capsule)
                .overlay {
                    if state == .open {
                        Capsule().strokeBorder(Palette.bone, lineWidth: Style.dotRing)
                    } else if colourOfLearnedNote(cell.item) != nil {
                        Capsule().strokeBorder(Palette.paceOutline, lineWidth: 1)
                    }
                }
        }
    }

    private func nameInk(_ cell: NeckMapLayout.Cell, state: NeckRegionState) -> Color {
        guard state == .lit else { return Palette.bone }
        return colourOfLearnedNote(cell.item) == nil ? Palette.onAccent : Palette.rosewoodDark
    }

    private func dotFill(_ cell: NeckMapLayout.Cell, state: NeckRegionState) -> Color {
        guard state == .lit else { return Palette.rosewoodDark }
        return colourOfLearnedNote(cell.item) ?? Palette.jade
    }

    private func bossTabs(_ layout: NeckMapLayout) -> some View {
        let columns = Array(repeating: GridItem(.fixed(NeckMapLayout.bossTabWidth), spacing: NeckMapLayout.bossTabGap), count: NeckMapLayout.bossColumns)
        return VStack(spacing: Spacing.xSmall) {
            Text("Bosses")
                .eyebrowStyle()
                .frame(height: NeckMapLayout.bossHeadingHeight)
            LazyVGrid(columns: columns, spacing: NeckMapLayout.bossTabGap) {
                ForEach(layout.bosses) { boss in
                    bossTab(boss)
                }
            }
        }
        .frame(width: NeckMapLayout.bossesWidth, height: layout.boardSize.height, alignment: .top)
    }

    private func bossTab(_ stage: PathStage) -> some View {
        let state = progress.neckState(of: stage)
        let isSelected = stage.index == selectedStageIndex
        return Button {
            onSelect(stage)
        } label: {
            Label("\(stage.number)", systemImage: bossSymbol(state))
                .font(Typeface.eyebrow)
                .monospacedDigit()
                .foregroundStyle(tabInk(state))
                .lineLimit(1)
                .frame(width: NeckMapLayout.bossTabWidth, height: NeckMapLayout.bossTabHeight)
                .background(tabFill(state), in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isSelected ? Palette.accent : tabBorder(state), lineWidth: isSelected ? Style.outlineWidth : Style.tabBorder)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(naming.spokenName(of: stage))
        .accessibilityValue(spokenState(state, of: stage))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func bossSymbol(_ state: NeckRegionState) -> String {
        switch state {
        case .lit: "crown.fill"
        case .open: "crown"
        case .fogged: "lock.fill"
        }
    }

    private func tabFill(_ state: NeckRegionState) -> Color {
        state == .lit ? Palette.jade : Palette.paper
    }

    private func tabInk(_ state: NeckRegionState) -> Color {
        switch state {
        case .lit: Palette.onAccent
        case .open: Palette.ink
        case .fogged: Palette.inkSoft
        }
    }

    private func tabBorder(_ state: NeckRegionState) -> Color {
        switch state {
        case .lit: Palette.jade
        case .open: Palette.amber
        case .fogged: Palette.inkFaint
        }
    }

    private func spokenState(_ state: NeckRegionState, of stage: PathStage) -> String {
        switch state {
        case .lit: "Finished"
        case .open: stage == progress.currentStage ? "Today's session teaches this stage" : "Open"
        case .fogged: "Not open yet"
        }
    }
}
