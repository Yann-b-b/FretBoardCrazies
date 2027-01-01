import SwiftUI

extension PathView {
    func stageCard(_ stage: PathStage) -> some View {
        let status = progress.status(of: stage)
        return VStack(alignment: .leading, spacing: Spacing.small) {
            stageCardHeading(stage)
            if stage.kind == .region, stage.items.count <= Self.mostNotesShownAsChips {
                ViewThatFits(in: .horizontal) {
                    noteChipRow(stage.items, fit: .roomy)
                    noteChipRow(stage.items, fit: .squeezedOntoOneRow)
                    stageNoteText("\(stage.items.count) notes on strings \(stage.strings.map(String.init).formatted(.list(type: .and)))")
                }
            }
            if stage.kind == .boss, status != .locked {
                let linksShown = mapStyle == .neck && status == .complete
                let linksSitBeside = bonus.stops(after: stage).count <= Self.mostBonusLinksBesideTheScope
                HStack(spacing: Spacing.medium) {
                    stageNoteText(naming.bossScope(of: stage))
                    Spacer(minLength: 0)
                    if linksShown, linksSitBeside {
                        bonusLinks(after: stage)
                    }
                }
                if linksShown, !linksSitBeside {
                    bonusLinks(after: stage)
                }
            }
            switch status {
            case .complete:
                HStack(spacing: Spacing.small) {
                    stageFreePlayButton(for: stage)
                    Button("All unlocked") { onStartDrill(viewModel.unlockedNotesDrill()) }
                        .buttonStyle(.sticker(.quiet))
                        .fixedSize()
                        .accessibilityHint("Free play, untimed, on every note of your finished stages")
                }
            case .current:
                HStack(spacing: Spacing.medium) {
                    stageFreePlayButton(for: stage)
                    stageNoteText(whatFinishes(stage))
                }
            case .open:
                HStack(spacing: Spacing.medium) {
                    stageFreePlayButton(for: stage)
                    stageNoteText("\(CompanionLook.name) comes back after stage \((progress.currentStage?.number ?? stage.number)). \(whatFinishes(stage))")
                }
            case .locked:
                stageNoteText(whatOpens(stage))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }

    func stageCardHeading(_ stage: PathStage) -> some View {
        VStack(alignment: .leading, spacing: Spacing.hairline) {
            HStack(alignment: .center, spacing: Spacing.small) {
                Text("Stage \(stage.number) · \(stage.chapter.shortTitle)")
                    .eyebrowStyle()
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                Spacer(minLength: 0)
                if stage.reason?.hasMoreToRead == true {
                    Button {
                        viewModel.showReason(for: stage)
                    } label: {
                        Label("Why it matters", systemImage: "book.fill")
                            .font(Typeface.eyebrow)
                            .foregroundStyle(Palette.accent)
                            .frame(minWidth: Sizing.tapTarget, minHeight: Sizing.tapTarget, alignment: .trailing)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .padding(.vertical, -Spacing.large)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                Text(naming.title(of: stage))
                    .font(Typeface.stat)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Typeface.tightFitScale)
                Spacer(minLength: 0)
                sprintBestTag(for: stage)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("path-stage-card")
            PathStageWhyNowLine(stage: stage, instrument: instrument, naming: naming)
        }
    }

    func sprintBestTag(for stage: PathStage) -> some View {
        let best = progress.sprintBest(of: stage, in: medium)
        return HStack(spacing: Spacing.small) {
            if best > 0 {
                Text("Best \(best)")
                    .font(Typeface.caption)
                    .foregroundStyle(best >= medium.passScore ? Palette.jade : Palette.inkSoft)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityLabel("Sprint best \(best)")
            }
            PathStarRow(earned: progress.stars(of: stage, in: medium), size: Self.cardStarSize)
        }
    }

    func stageFreePlayButton(for stage: PathStage) -> some View {
        Button("Free play") { onStartDrill(viewModel.stageFreePlayDrill(for: stage)) }
            .buttonStyle(.sticker(.quiet))
            .fixedSize()
            .accessibilityHint("Untimed, on this stage's \(stage.items.count) notes only")
    }

    func stageNoteText(_ note: String) -> some View {
        Text(note)
            .font(Typeface.caption)
            .foregroundStyle(Palette.inkSoft)
            .fixedSize(horizontal: false, vertical: true)
    }

    func noteChipRow(_ items: [DrillItemKey], fit: NoteChipFit) -> some View {
        HStack(spacing: fit.gapBetweenChips) {
            ForEach(items, id: \.self) { item in
                noteChip(item, fit: fit)
            }
        }
    }

    func noteChip(_ item: DrillItemKey, fit: NoteChipFit) -> some View {
        let itemStats = viewModel.stats[item]
        let level = MasteryLevel.from(box: itemStats?.box ?? 0, attempts: itemStats?.attempts ?? 0, masteredBox: PathProgress.learnedBox)
        return HStack(spacing: Spacing.xSmall) {
            Circle()
                .fill(Palette.rosewoodLight)
                .frame(width: fit.dotSize + fit.dotMargin, height: fit.dotSize + fit.dotMargin)
                .overlay { MasteryDot(level: level, size: fit.dotSize) }
            Text(item.noteName.displayName(style: notation.style))
                .font(fit.font)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(fit.smallestTextScale)
                .fixedSize(horizontal: fit == .roomy, vertical: true)
        }
        .padding(.leading, Spacing.xSmall)
        .padding(.trailing, fit.trailingPadding)
        .padding(.vertical, Spacing.xSmall)
        .background(Palette.inkFaint, in: .capsule)
    }

    func whatOpens(_ stage: PathStage) -> String {
        let holds = stage.kind == .boss ? "\(naming.bossScope(of: stage)) " : ""
        return "\(holds)\(naming.whatOpens(stage)) Score \(medium.passScore) in its sprint to test out of it now."
    }

    func whatFinishes(_ stage: PathStage) -> String {
        "Learn \(PathProgress.learnedNeeded(in: stage)) or sprint \(medium.passScore) to finish."
    }
}
