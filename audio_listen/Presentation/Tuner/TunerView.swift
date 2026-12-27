import SwiftUI

struct TunerView: View {
    @StateObject private var viewModel: TunerViewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @EnvironmentObject private var notation: NotationSettings

    private static let loudAmplitude: Float = 0.25
    private static let dialMaxDiameter: CGFloat = 320
    private static let ringWidth: CGFloat = 10
    private static let ringInset: CGFloat = 12
    private static let ringStart = Angle.degrees(-90)

    private var compact: Bool { verticalSizeClass == .compact }
    private var noteSize: CGFloat { compact ? 64 : 96 }

    private var inputLevel: Double {
        Double(min(max(viewModel.amplitude / Self.loudAmplitude, 0), 1))
    }

    init(viewModel: TunerViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(spacing: Spacing.medium) {
            HStack {
                Text("Tuner")
                    .screenTitleStyle()
                if let instrument = viewModel.retunedInstrument {
                    OpenStringTargets(instrument: instrument, targetString: viewModel.targetString)
                }
                Spacer(minLength: 0)
            }
            if viewModel.isMicrophoneAccessDenied {
                MicrophoneAccessNotice()
                    .frame(maxHeight: .infinity)
            } else {
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(Typeface.body)
                        .foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center)
                }
                dial
            }
            Button(action: toggleListening) {
                Label(viewModel.isListening ? "Stop" : "Start", systemImage: viewModel.isListening ? "stop.fill" : "mic.fill")
            }
            .buttonStyle(.sticker(viewModel.isListening ? .quiet : .primary))
        }
        .padding(.horizontal, compact ? Spacing.medium : Spacing.xLarge)
        .padding(.vertical, compact ? Spacing.small : Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-tuner") }
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.isListening)
        .onDisappear {
            viewModel.stopListening()
        }
    }

    private var dial: some View {
        ZStack {
            Circle()
                .fill(Palette.paper)
                .cutShadow()
            Circle()
                .inset(by: Self.ringInset)
                .stroke(Palette.inkFaint, lineWidth: Self.ringWidth)
            Circle()
                .inset(by: Self.ringInset)
                .trim(from: 0, to: inputLevel)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: Self.ringWidth, lineCap: .round))
                .rotationEffect(Self.ringStart)
                .animation(Motion.settle, value: inputLevel)
            VStack(spacing: 0) {
                if viewModel.isListening {
                    Text(viewModel.currentNote?.displayName(style: notation.style) ?? "—")
                        .font(Typeface.display(noteSize))
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                        .animation(Motion.bouncy, value: viewModel.currentNote)
                    Text(String(format: "%.1f Hz", viewModel.frequency))
                        .font(Typeface.stat)
                        .foregroundStyle(Palette.inkSoft)
                        .monospacedDigit()
                    TuningMeter(cents: viewModel.centsFromNote)
                        .padding(.top, Spacing.small)
                } else {
                    Image(systemName: "tuningfork")
                        .font(Typeface.display(noteSize))
                        .foregroundStyle(Palette.accent)
                        .padding(.bottom, Spacing.small)
                    Text("Tap Start, then pluck a string")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: Self.dialMaxDiameter, maxHeight: Self.dialMaxDiameter)
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityValue(viewModel.isListening ? TuningMeter.verdict(for: viewModel.centsFromNote) : "Not listening")
    }

    private func toggleListening() {
        if viewModel.isListening {
            viewModel.stopListening()
        } else {
            viewModel.startListening()
        }
    }
}

private struct TuningMeter: View {
    private static let rangeCents = 50.0
    private static let trackWidth: CGFloat = 150
    private static let trackHeight: CGFloat = 6
    private static let centreTickHeight: CGFloat = 16
    private static let needleSize: CGFloat = 16

    let cents: Double

    private var accuracy: TuningAccuracy { .from(cents: cents) }

    private var needleOffset: CGFloat {
        let clamped = min(max(cents, -Self.rangeCents), Self.rangeCents)
        return CGFloat(clamped / Self.rangeCents) * Self.trackWidth / 2
    }

    private var tint: Color { accuracy == .inTune ? Palette.jade : Palette.accent }

    static func verdict(for cents: Double) -> String {
        let distance = abs(cents).formatted(.number.precision(.fractionLength(0)))
        switch TuningAccuracy.from(cents: cents) {
        case .inTune: return "In tune"
        case .flat: return "\(distance) cents flat"
        case .sharp: return "\(distance) cents sharp"
        }
    }

    var body: some View {
        VStack(spacing: Spacing.xSmall) {
            ZStack {
                Capsule()
                    .fill(Palette.inkFaint)
                    .frame(width: Self.trackWidth, height: Self.trackHeight)
                Capsule()
                    .fill(Palette.inkSoft)
                    .frame(width: Spacing.hairline, height: Self.centreTickHeight)
                Circle()
                    .fill(tint)
                    .frame(width: Self.needleSize, height: Self.needleSize)
                    .offset(x: needleOffset)
                    .animation(Motion.settle, value: needleOffset)
            }
            Text(Self.verdict(for: cents))
                .font(Typeface.caption)
                .foregroundStyle(tint)
                .contentTransition(.numericText())
        }
    }
}
