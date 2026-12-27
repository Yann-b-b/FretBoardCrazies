import SwiftUI

struct CoachCard<Content: View>: View {
    let title: String
    let isLocked: Bool
    let lockedLabel: String
    let onUnlock: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        if isLocked {
            Button(action: onUnlock) { card }
                .buttonStyle(.plain)
                .accessibilityLabel("\(lockedLabel), locked")
                .accessibilityHint("Shows what Pro adds")
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                Text(title)
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                if isLocked {
                    ProLockBadge()
                }
            }
            content
            Spacer(minLength: 0)
        }
        .padding(Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .paperPanel()
        .contentShape(.rect(cornerRadius: Radius.panel))
    }
}

struct FocusDrillCard: View {
    let title: String
    let pitch: String
    let finding: String
    let startTitle: String
    let canStart: Bool
    let isSubscribed: Bool
    let onStart: () -> Void
    let onUnlock: () -> Void

    var body: some View {
        CoachCard(title: title, isLocked: !isSubscribed, lockedLabel: title, onUnlock: onUnlock) {
            Text(isSubscribed ? finding : pitch)
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            if isSubscribed && canStart {
                Spacer(minLength: 0)
                Button(action: onStart) {
                    Label(startTitle, systemImage: "play.fill")
                }
                .buttonStyle(.sticker(.primary, fillsWidth: true))
            }
        }
    }
}

struct MasteryBreakdownCard: View {
    enum Grouping: String, CaseIterable {
        case string = "String"
        case note = "Note"
    }

    let strings: [MasteryShare]
    let notes: [MasteryShare]
    let instrument: Instrument
    let isSubscribed: Bool
    let onUnlock: () -> Void

    @EnvironmentObject private var notation: NotationSettings
    @State private var grouping = Grouping.string

    private static let barHeight: CGFloat = 8
    private static let nameWidth: CGFloat = 52
    private static let countWidth: CGFloat = 44
    private static let reactionWidth: CGFloat = 44
    private static let groupingWidth: CGFloat = 150
    private static let noteColumns = [GridItem(.flexible(), spacing: Spacing.large), GridItem(.flexible(), spacing: Spacing.large)]

    var body: some View {
        CoachCard(title: "Mastery by \(grouping.rawValue.lowercased())", isLocked: !isSubscribed, lockedLabel: "Mastery by string and note", onUnlock: onUnlock) {
            if isSubscribed {
                ChoiceChips(
                    options: Grouping.allCases.map { ChoiceChips.Option(value: $0, title: $0.rawValue) },
                    selection: $grouping
                )
                .frame(width: Self.groupingWidth)
            }
            rows
                .coachContentLocked(!isSubscribed)
        }
    }

    @ViewBuilder
    private var rows: some View {
        switch grouping {
        case .string:
            VStack(spacing: Spacing.small) {
                ForEach(strings) { share in
                    row(share, name: stringName(share.id), spokenName: "String \(share.id)", showsReaction: true)
                }
            }
        case .note:
            LazyVGrid(columns: Self.noteColumns, spacing: Spacing.small) {
                ForEach(notes) { share in
                    let name = NoteName(rawValue: share.id)?.displayName(style: notation.style) ?? ""
                    row(share, name: name, spokenName: name, showsReaction: false)
                }
            }
        }
    }

    private func row(_ share: MasteryShare, name: String, spokenName: String, showsReaction: Bool) -> some View {
        HStack(spacing: Spacing.small) {
            Text(name)
                .font(Typeface.caption)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .frame(width: showsReaction ? Self.nameWidth : Self.nameWidth / 2, alignment: .leading)
            Capsule()
                .fill(Palette.inkFaint)
                .frame(height: Self.barHeight)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Palette.jade)
                            .frame(width: proxy.size.width * share.fraction)
                    }
                }
            Text("\(share.mastered) / \(share.total)")
                .font(Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .frame(width: Self.countWidth, alignment: .trailing)
            if showsReaction {
                Text(reactionText(share) ?? "—")
                    .font(Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.inkSoft)
                    .frame(width: Self.reactionWidth, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenName)
        .accessibilityValue(["\(share.mastered) of \(share.total) mastered", reactionText(share).map { "average \($0)" }].compactMap(\.self).joined(separator: ", "))
    }

    private func reactionText(_ share: MasteryShare) -> String? {
        share.averageReaction.map { "\($0.formatted(.number.precision(.fractionLength(1)))) s" }
    }

    private func stringName(_ string: Int) -> String {
        guard let openNote = instrument.note(at: string, fret: instrument.strings[string - 1].startFret) else { return "\(string)" }
        return "\(string) · \(openNote.name.displayName(style: notation.style))"
    }
}

struct WeeklyReportCard: View {
    let report: WeeklyReport
    let pace: PaceForecast?
    let isSubscribed: Bool
    let onUnlock: () -> Void

    var body: some View {
        CoachCard(title: "Weekly report and pace", isLocked: !isSubscribed, lockedLabel: "Weekly report and pace", onUnlock: onUnlock) {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                HStack(alignment: .top, spacing: Spacing.medium) {
                    CoachFigure(title: "Notes", value: "\(report.thisWeek.notes)", detail: signed(report.notesChange))
                    CoachFigure(title: "Days", value: "\(report.thisWeek.daysPractised) / \(WeeklyReport.daysPerWeek)", detail: "last week \(report.lastWeek.daysPractised)")
                    CoachFigure(title: "Average", value: reaction(report.thisWeek.averageReaction), detail: report.reactionChange.map(signedSeconds) ?? "no earlier week")
                }
                Text(summary)
                    .font(Typeface.body)
                    .foregroundStyle(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                Label(paceText, systemImage: "speedometer")
                    .font(Typeface.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .coachContentLocked(!isSubscribed)
        }
    }

    private var summary: String {
        guard report.thisWeek.notes > 0 else { return "No practice in the last \(WeeklyReport.daysPerWeek) days. A short session gets the week going." }
        let mastered = report.newlyMastered > 0 ? "\(report.newlyMastered) more notes mastered than a week ago." : "No newly mastered notes yet this week."
        guard let change = report.reactionChange else { return mastered }
        return mastered + (change < 0 ? " You are answering faster than last week." : " Answers were a touch slower than last week.")
    }

    private var paceText: String {
        guard let pace else { return "Your pace shows after a few days of practice." }
        let perWeek = pace.notesPerWeek.formatted(.number.precision(.fractionLength(0...1)))
        switch pace.weeksToMasterEverything {
        case 0: return "Your pace: every note is mastered."
        case .some(let weeks): return "Your pace: \(perWeek) notes mastered a week. Every note in about \(weeks) \(weeks == 1 ? "week" : "weeks")."
        case nil: return "Your pace: no newly mastered notes in the last \(Pace.windowDays) days."
        }
    }

    private func signed(_ change: Int) -> String {
        "\(change >= 0 ? "+" : "−")\(abs(change)) on last week"
    }

    private func signedSeconds(_ change: TimeInterval) -> String {
        "\(change > 0 ? "+" : "−")\(abs(change).formatted(.number.precision(.fractionLength(2)))) s"
    }

    private func reaction(_ seconds: TimeInterval?) -> String {
        seconds.map { "\($0.formatted(.number.precision(.fractionLength(2)))) s" } ?? "—"
    }
}

struct CoachFigure: View {
    let title: String
    let value: String
    let detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .eyebrowStyle()
            Text(value)
                .font(Typeface.stat)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
            if let detail {
                Text(detail)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.inkSoft)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Typeface.tightFitScale)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private enum CoachLock {
    static let blur: CGFloat = 5
}

extension View {
    func coachContentLocked(_ isLocked: Bool) -> some View {
        redacted(reason: isLocked ? .placeholder : [])
            .blur(radius: isLocked ? CoachLock.blur : 0)
            .accessibilityHidden(isLocked)
    }
}

struct CoachIntroduction: View {
    let tip: CoachTip
    let isSubscribed: Bool
    let onUnlock: () -> Void

    @Environment(\.activeStyle) private var activeStyle

    private static let companionSize: CGFloat = 64

    var body: some View {
        HStack(spacing: Spacing.medium) {
            CompanionView(look: activeStyle.companion, expression: isSubscribed ? .cheer : .wink)
                .frame(width: Self.companionSize, height: Self.companionSize)
            SpeechBubble(text: message)
            if !isSubscribed {
                Button("See Pro", action: onUnlock)
                    .buttonStyle(.sticker(.quiet))
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var message: String {
        guard isSubscribed else {
            return "I'm \(CompanionLook.name). With Pro I turn your own practice history into drills and insights made for you."
        }
        switch tip {
        case .startDrilling:
            return "Play a few notes and I'll find what to work on."
        case .weakestString(let string, let mastered, let total):
            return "String \(string) needs the most love: \(mastered) of \(total) notes mastered. Try a few rounds there."
        case .everythingMastered:
            return "Every note mastered! Keep them fresh with the dust-off drill."
        }
    }
}
