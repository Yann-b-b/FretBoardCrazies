import SwiftUI

struct TunerView: View {
    @StateObject private var viewModel: TunerViewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass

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
                Text("Guitar Tuner")
                    .screenTitleStyle()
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
                    Text(viewModel.currentNote)
                        .font(Typeface.display(noteSize))
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                        .animation(Motion.bouncy, value: viewModel.currentNote)
                    Text(String(format: "%.1f Hz", viewModel.frequency))
                        .font(Typeface.stat)
                        .foregroundStyle(Palette.accent)
                        .monospacedDigit()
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
        .accessibilityValue(String(format: "Input level %.0f percent", inputLevel * 100))
    }

    private func toggleListening() {
        if viewModel.isListening {
            viewModel.stopListening()
        } else {
            viewModel.startListening()
        }
    }
}
