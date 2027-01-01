import SwiftUI

extension PathView {
    func sprintCard(for stage: PathStage) -> some View {
        let isLocked = progress.status(of: stage) == .locked
        return VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                Text(sprintCardTitle(isLocked: isLocked))
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                if offeredMediums.count > 1, mapStyle == .neck {
                    mediumSwitch(for: stage)
                }
            }
            Text(sprintNote(for: stage, isLocked: isLocked))
                .font(Typeface.caption)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                onStartDrill(viewModel.sprintDrill(for: stage, in: medium))
            } label: {
                Label(isLocked ? "Test out" : "Sprint", systemImage: "bolt.fill")
            }
            .buttonStyle(.sticker(.primary, fillsWidth: true))
            .accessibilityHint("One minute on this stage's notes for up to \(PathStars.perSprint) stars")
        }
        .padding(Spacing.large)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
    }


    func sprintCardTitle(isLocked: Bool) -> String {
        let name = isLocked ? "Test out" : "Sprint"
        return offeredMediums.count > 1 ? "\(medium.title) \(name.lowercased())" : name
    }

    func mediumSwitch(for stage: PathStage) -> some View {
        HStack(spacing: Spacing.small) {
            ForEach(offeredMediums.filter { $0 != medium }) { alternative in
                Button {
                    chosenMediumName = alternative.rawValue
                } label: {
                    PathGhostSign(medium: alternative, stageStatus: progress.status(of: stage), stars: progress.stars(of: stage, in: alternative))
                        .frame(width: Sizing.tapTarget, height: PathGhostSign.height)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(alternative.title)
                .accessibilityValue("\(progress.stars(of: stage, in: alternative)) of \(PathStars.perSprint) stars")
                .accessibilityHint("Sprint this stage with \(alternative.title)")
            }
        }
        .sensoryFeedback(.selection, trigger: chosenMediumName)
    }

    func sprintNote(for stage: PathStage, isLocked: Bool) -> String {
        let scores = medium.starScores.map(String.init).formatted(.list(type: .and))
        let minute = offeredMediums.count > 1 ? "\(medium.summary), for one minute." : "One minute on this stage's \(stage.items.count) notes."
        let right = medium.answersThatScore
        return isLocked
            ? "\(minute) \(medium.passScore) \(right) passes the stage early."
            : "\(minute) \(scores) \(right) earn the stars."
    }
}
