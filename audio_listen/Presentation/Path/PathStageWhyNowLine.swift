import SwiftUI

struct PathStageWhyNowLine: View {
    let stage: PathStage
    let instrument: Instrument
    let naming: PathStageNaming

    private static let smallestTextScale = 0.8

    var body: some View {
        Text(text)
            .font(Typeface.caption)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(Self.smallestTextScale)
            .accessibilityLabel(stage.reason == nil ? text : "Why now: \(text)")
            .accessibilityIdentifier("path-stage-why-now")
    }

    private var text: String {
        guard let reason = stage.reason else {
            return "The order follows \(Tunings.standard(for: instrument).name.lowercased()) tuning; your notes differ."
        }
        return naming.shownAsSentence(reason.whyNow)
    }
}
