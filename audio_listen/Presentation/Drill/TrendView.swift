import Charts
import SwiftUI

struct TrendView: View {
    let history: [DailyRecord]
    var lockedDayCount: Int?
    var onUnlock: () -> Void = {}

    enum Metric: String, CaseIterable, Identifiable {
        case reps = "Reps"
        case mastered = "Mastered"
        case reaction = "Avg s"
        var id: String { rawValue }
    }

    private static let metricPickerMaxWidth: CGFloat = 360
    private static let chartMinHeight: CGFloat = 160
    private static let emptyStateMinHeight: CGFloat = 120
    private static let lineWidth: CGFloat = 3
    private static let areaOpacity = 0.28

    @State private var metric: Metric = .reps

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            HStack(spacing: Spacing.medium) {
                Text("Trend")
                    .font(Typeface.sectionTitle)
                    .foregroundStyle(Palette.ink)
                if lockedDayCount == nil {
                    Text("Full history")
                        .eyebrowStyle()
                }
                Spacer(minLength: 0)
                ChoiceChips(
                    options: Metric.allCases.map { ChoiceChips.Option(value: $0, title: $0.rawValue) },
                    selection: $metric
                )
                .frame(maxWidth: Self.metricPickerMaxWidth)
            }

            if history.count < 2 {
                emptyState
            } else {
                chart
            }
            if let lockedDayCount {
                Button(action: onUnlock) {
                    HStack(spacing: Spacing.small) {
                        ProLockBadge()
                        Text(lockedHistoryText(lockedDayCount))
                            .font(Typeface.caption)
                            .foregroundStyle(Palette.inkSoft)
                            .lineLimit(1)
                            .minimumScaleFactor(Typeface.tightFitScale)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: Sizing.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Full history, locked")
                .accessibilityHint("Shows what Pro adds")
            }
        }
        .padding(Spacing.large)
        .paperPanel()
    }

    private func lockedHistoryText(_ lockedDayCount: Int) -> String {
        let shown = "Showing the last \(TrendWindow.freeDays) days."
        return lockedDayCount > 0 ? "\(shown) Earlier days in your full history: \(lockedDayCount)." : "\(shown) Pro keeps your full history."
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.small) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(Typeface.display(Spacing.xxLarge))
                .foregroundStyle(Palette.accent)
            Text("Play on more days to see your trend.")
                .font(Typeface.body)
                .foregroundStyle(Palette.inkSoft)
        }
        .frame(maxWidth: .infinity, minHeight: Self.emptyStateMinHeight)
    }

    private var chart: some View {
        Chart(history, id: \.dayStart) { record in
            AreaMark(
                x: .value("Day", record.dayStart),
                y: .value(metric.rawValue, value(for: record))
            )
            .interpolationMethod(.monotone)
            .foregroundStyle(
                LinearGradient(
                    colors: [Palette.accent.opacity(Self.areaOpacity), Palette.accent.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            LineMark(
                x: .value("Day", record.dayStart),
                y: .value(metric.rawValue, value(for: record))
            )
            .interpolationMethod(.monotone)
            .lineStyle(StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round))
            .foregroundStyle(Palette.accent)
            .symbol(.circle)
        }
        .frame(minHeight: Self.chartMinHeight)
        .animation(Motion.settle, value: metric)
    }

    private func value(for record: DailyRecord) -> Double {
        switch metric {
        case .reps: Double(record.reps)
        case .mastered: Double(record.masteredSnapshot)
        case .reaction: record.averageReaction
        }
    }
}
