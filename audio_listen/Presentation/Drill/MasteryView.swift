import SwiftUI

struct MasteryView: View {
    private let progressRepository: DrillProgressRepositoryProtocol
    private let dailyHistoryStore: DailyHistoryStore
    private let masteredBox: Int
    private let instrument: Instrument
    private let clock: Clock
    private let paceScale: PaceScale
    private let loadPracticeTotals: () -> PracticeTotals
    private let onStartFocusedDrill: (FocusedDrill) -> Void

    @EnvironmentObject private var subscription: SubscriptionState
    @EnvironmentObject private var notation: NotationSettings
    @State private var weakSpots: [DrillItemKey] = []
    @State private var rustyNotes: [DrillItemKey] = []
    @State private var stringShares: [MasteryShare] = []
    @State private var noteShares: [MasteryShare] = []
    @State private var coachTip = CoachTip.startDrilling
    @State private var isShowingPaywall = false
    @State private var heatmap: [DrillItemKey: MasteryLevel] = [:]
    @State private var paces: [DrillItemKey: Double] = [:]
    @State private var totals: (unseen: Int, learning: Int, mastered: Int) = (0, 0, 0)
    @State private var beltRank: BeltRank
    @State private var history: [DailyRecord] = []
    @State private var practiceTotals = PracticeTotals(tally: PracticeTally())

    init(progressRepository: DrillProgressRepositoryProtocol, dailyHistoryStore: DailyHistoryStore, instrument: Instrument, clock: Clock, paceScale: PaceScale, practiceTotals: @escaping () -> PracticeTotals, masteredBox: Int = DrillTuning.maxBox, onStartFocusedDrill: @escaping (FocusedDrill) -> Void) {
        self.onStartFocusedDrill = onStartFocusedDrill
        self.progressRepository = progressRepository
        self.dailyHistoryStore = dailyHistoryStore
        self.instrument = instrument
        self.clock = clock
        self.paceScale = paceScale
        self.loadPracticeTotals = practiceTotals
        self.masteredBox = masteredBox
        _beltRank = State(initialValue: BeltRank.from(stats: [:], maxBox: masteredBox, universeSize: DrillTuning.universeSize(for: instrument)))
    }

    private static let fretboardHeight: CGFloat = 200
    private static let ladderBeltHeight: CGFloat = 30
    private static let currentBeltScale = 1.3
    private static let unearnedBeltOpacity = 0.4
    private static let rankBarHeight: CGFloat = 8
    private static let swatchSize: CGFloat = 24
    private static let swatchDotSize: CGFloat = 12
    private static let swatchPace = 0.5

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                HStack(alignment: .top, spacing: Spacing.large) {
                    rankSummary
                    Spacer(minLength: 0)
                    beltLadder
                }
                FretboardView(heatmap: heatmap, paces: paces, minHeight: Self.fretboardHeight, instrument: instrument)
                    .frame(height: Self.fretboardHeight)
                    .accessibilityIdentifier("mastery-heatmap")
                legendTag
                coach
                TrendView(history: history)
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
        }
        .scrollRestingOnLaunchGrid()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-progress") }
        .onAppear(perform: reload)
        .paywall(isPresented: $isShowingPaywall)
    }

    @ViewBuilder
    private var coach: some View {
        CoachIntroduction(tip: coachTip, isSubscribed: subscription.isSubscribed, onUnlock: showPaywall)
        HStack(alignment: .top, spacing: Spacing.large) {
            FocusDrillCard(
                title: "Weak spots drill",
                pitch: "\(CompanionLook.name) finds the notes that slow you down and drills only those. Never notes you have not met yet.",
                finding: weakSpotsFinding,
                startTitle: "Drill weak spots",
                canStart: !weakSpots.isEmpty,
                isSubscribed: subscription.isSubscribed,
                onStart: { startFocusDrill(title: "Weak spots", items: weakSpots) },
                onUnlock: showPaywall
            )
            FocusDrillCard(
                title: "Dust-off drill",
                pitch: "\(CompanionLook.name) brings back notes you have not played for \(RustyNotes.staleAfterDays) days, before they fade.",
                finding: rustyNotesFinding,
                startTitle: "Dust off these notes",
                canStart: !rustyNotes.isEmpty,
                isSubscribed: subscription.isSubscribed,
                onStart: { startFocusDrill(title: "Dust-off", items: rustyNotes) },
                onUnlock: showPaywall
            )
        }
        .fixedSize(horizontal: false, vertical: true)
        HStack(alignment: .top, spacing: Spacing.large) {
            MasteryBreakdownCard(
                strings: sharesACoachCardMayShow(stringShares),
                notes: sharesACoachCardMayShow(noteShares),
                instrument: instrument,
                isSubscribed: subscription.isSubscribed,
                onUnlock: showPaywall
            )
            WeeklyReportCard(
                report: WeeklyReport(history: historyACoachCardMayShow, now: clock.now(), calendar: .current),
                pace: Pace.forecast(
                    history: historyACoachCardMayShow,
                    masteredNow: totals.mastered,
                    universeSize: instrument.drillUniverse.count,
                    now: clock.now(),
                    calendar: .current
                ),
                isSubscribed: subscription.isSubscribed,
                onUnlock: showPaywall
            )
        }
        .fixedSize(horizontal: false, vertical: true)
        TotalsCard(totals: practiceTotals, isSubscribed: subscription.isSubscribed, onUnlock: showPaywall)
    }

    private var historyACoachCardMayShow: [DailyRecord] {
        subscription.isSubscribed ? history : []
    }

    private func sharesACoachCardMayShow(_ shares: [MasteryShare]) -> [MasteryShare] {
        subscription.isSubscribed ? shares : shares.map { MasteryShare(id: $0.id, mastered: 0, total: 0, averageReaction: nil) }
    }

    private var weakSpotsFinding: String {
        guard !weakSpots.isEmpty else {
            return "No weak spots right now. Keep drilling and \(CompanionLook.name) will flag the notes that slow you down."
        }
        return "Your \(weakSpots.count) slowest notes, all ones you have already met: \(names(of: weakSpots))"
    }

    private var rustyNotesFinding: String {
        guard !rustyNotes.isEmpty else {
            return "Nothing rusty. Every note you know was played in the last \(RustyNotes.staleAfterDays) days."
        }
        return "\(rustyNotes.count) notes not played for \(RustyNotes.staleAfterDays) days or more: \(names(of: rustyNotes))"
    }

    private func names(of items: [DrillItemKey]) -> String {
        items.map { "\($0.noteName.displayName(style: notation.style)) on \($0.string)" }.joined(separator: " · ")
    }

    private func showPaywall() {
        isShowingPaywall = true
    }

    private func startFocusDrill(title: String, items: [DrillItemKey]) {
        onStartFocusedDrill(FocusedDrill(
            origin: .coach,
            title: title,
            detail: "\(CompanionLook.name) picked \(items.count) notes you already know. Only these are asked.",
            items: items,
            session: nil
        ))
    }

    private var rankSummary: some View {
        VStack(alignment: .leading, spacing: Spacing.hairline) {
            Text("Progress")
                .screenTitleStyle()
            Text("\(beltRank.belt.displayName) belt")
                .font(Typeface.sectionTitle)
                .foregroundStyle(Palette.ink)
        }
    }

    private var beltLadder: some View {
        VStack(spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                ForEach(Belt.allCases, id: \.self) { belt in
                    let isCurrent = belt == beltRank.belt
                    let isEarned = !belt.outranks(beltRank.belt)
                    Image(decorative: belt.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: Self.ladderBeltHeight)
                        .scaleEffect(isCurrent ? Self.currentBeltScale : 1)
                        .opacity(isEarned ? 1 : Self.unearnedBeltOpacity)
                }
            }
            HStack(spacing: Spacing.small) {
                Text(beltRank.belt == .black ? "Max rank" : "Progress to next belt")
                    .eyebrowStyle()
                rankBar
            }
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.small)
        .paperPanel()
        .animation(Motion.bouncy, value: beltRank)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(beltRank.belt.displayName) belt")
        .accessibilityValue(beltRank.fractionToNext.formatted(.percent.precision(.fractionLength(0))))
    }

    private var rankBar: some View {
        Capsule()
            .fill(Palette.inkFaint)
            .frame(height: Self.rankBarHeight)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(Palette.accent)
                        .frame(width: max(Self.rankBarHeight, proxy.size.width * beltRank.fractionToNext))
                }
            }
    }

    private var legendTag: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.medium) {
                levelCounts
                Capsule()
                    .fill(Palette.inkFaint)
                    .frame(width: Spacing.hairline, height: Spacing.large)
                PaceLegend()
            }
            .frame(height: Sizing.tapTarget)
            VStack(spacing: Spacing.xSmall) {
                levelCounts
                PaceLegend()
            }
            .padding(.vertical, Spacing.small)
        }
        .padding(.horizontal, Spacing.large)
        .paperPanel(cornerRadius: Sizing.tapTarget / 2)
    }

    private var levelCounts: some View {
        HStack(spacing: Spacing.medium) {
            legend(label: "Unseen", count: totals.unseen) { MasteryDot(level: .unseen, size: Self.swatchDotSize) }
            legend(label: "Learning", count: totals.learning) { PaceDot(pace: Self.swatchPace, isMastered: false, size: Self.swatchDotSize) }
            legend(label: "Mastered", count: totals.mastered) { PaceDot(pace: Self.swatchPace, isMastered: true, size: Self.swatchDotSize) }
        }
    }

    private func legend(label: String, count: Int, @ViewBuilder dot: () -> some View) -> some View {
        HStack(spacing: Spacing.small) {
            Circle()
                .fill(Palette.rosewoodLight)
                .frame(width: Self.swatchSize, height: Self.swatchSize)
                .overlay { dot() }
            Text(label)
                .eyebrowStyle()
            Text("\(count)")
                .font(Typeface.stat)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    private func reload() {
        let stats = progressRepository.loadAll(for: instrument)
        let universe = instrument.drillUniverse
        var map: [DrillItemKey: MasteryLevel] = [:]
        var u = 0, l = 0, m = 0
        for key in universe {
            let s = stats[key]
            let level = MasteryLevel.from(box: s?.box ?? 0, attempts: s?.attempts ?? 0, masteredBox: masteredBox)
            map[key] = level
            switch level {
            case .unseen: u += 1
            case .learning: l += 1
            case .mastered: m += 1
            }
        }
        heatmap = map
        paces = paceScale.paces(of: universe, stats: stats)
        totals = (u, l, m)
        beltRank = BeltRank.from(stats: stats, maxBox: masteredBox, universeSize: DrillTuning.universeSize(for: instrument))
        history = dailyHistoryStore.history(for: instrument)
        weakSpots = WeakSpots.items(stats: stats, universe: universe, maxBox: masteredBox)
        rustyNotes = RustyNotes.items(stats: stats, universe: universe, now: clock.now(), calendar: .current)
        stringShares = MasteryBreakdown.byString(stats: stats, universe: universe, stringCount: instrument.stringCount, maxBox: masteredBox)
        noteShares = MasteryBreakdown.byNote(stats: stats, universe: universe, maxBox: masteredBox)
        coachTip = CoachTip.tip(stats: stats, strings: stringShares)
        practiceTotals = loadPracticeTotals()
    }
}
