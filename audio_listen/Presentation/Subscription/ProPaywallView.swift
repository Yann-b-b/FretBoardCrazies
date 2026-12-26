import SwiftUI

struct ProPaywallView: View {
    @EnvironmentObject private var subscription: SubscriptionState
    @Environment(\.dismiss) private var dismiss

    private struct Benefit: Identifiable {
        let systemImage: String
        let title: String
        let detail: String
        var id: String { title }
    }

    private static let benefits = [
        Benefit(systemImage: "scope", title: "Weak spots drill", detail: "Only the notes that slow you down"),
        Benefit(systemImage: "clock.arrow.circlepath", title: "Dust-off drill", detail: "Brings back notes before they fade"),
        Benefit(systemImage: "chart.bar.doc.horizontal", title: "Mastery by string and note", detail: "See what you know and what you avoid"),
        Benefit(systemImage: "calendar", title: "Weekly report and pace", detail: "Your week, and when you will finish"),
        Benefit(systemImage: "chart.line.uptrend.xyaxis", title: "Full history", detail: "Every day, not just the last \(TrendWindow.freeDays)"),
        Benefit(systemImage: "sparkles", title: "Pro looks", detail: "A board, a flame and 3 outfits for Riff")
    ]

    private static let termsURL = URL(string: "https://example.com/fretboardmastery/terms")
    private static let privacyURL = URL(string: "https://example.com/fretboardmastery/privacy")
    private static let proOutfit = CompanionLook(wearing: [Cosmetics.goldFeathers, Cosmetics.crown, Cosmetics.starShades])
    private static let companionSize: CGFloat = 150
    private static let benefitIconWidth: CGFloat = 26
    private static let pitchMaxWidth: CGFloat = 520
    private static let benefitColumns = [GridItem(.flexible(), spacing: Spacing.medium), GridItem(.flexible(), spacing: Spacing.medium)]

    var body: some View {
        ScrollView {
            HStack(alignment: .center, spacing: Spacing.large) {
                VStack(spacing: Spacing.small) {
                    CompanionView(look: Self.proOutfit, expression: .cheer)
                        .frame(width: Self.companionSize, height: Self.companionSize)
                    Text("Every instrument and every drill stays free.")
                        .font(Typeface.caption)
                        .foregroundStyle(Palette.inkSoft)
                        .multilineTextAlignment(.center)
                        .frame(width: Self.companionSize)
                }
                pitch
                    .frame(maxWidth: Self.pitchMaxWidth, alignment: .leading)
                    .padding(.horizontal, Spacing.large)
                    .padding(.vertical, Spacing.medium)
                    .paperPanel()
            }
            .padding(.leading, Spacing.large)
            .padding(.trailing, Spacing.large + Sizing.tapTarget)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { PaperBackdrop(assetName: "bg-welcome") }
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(Typeface.control)
                    .foregroundStyle(Palette.ink)
                    .frame(width: Sizing.tapTarget, height: Sizing.tapTarget)
                    .paperPanel(cornerRadius: Sizing.tapTarget / 2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
            .padding(Spacing.medium)
        }
        .task {
            if subscription.offers.isEmpty {
                await subscription.loadOffers()
            }
        }
        .onChange(of: subscription.isSubscribed) { _, isSubscribed in
            if isSubscribed { dismiss() }
        }
    }

    private var pitch: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            VStack(alignment: .leading, spacing: 0) {
                Text("FretBoardMastery Pro")
                    .eyebrowStyle()
                Text("Let \(CompanionLook.name) coach you")
                    .font(Typeface.screenTitle)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            LazyVGrid(columns: Self.benefitColumns, alignment: .leading, spacing: Spacing.small) {
                ForEach(Self.benefits) { benefit in
                    HStack(spacing: Spacing.small) {
                        Image(systemName: benefit.systemImage)
                            .font(Typeface.sectionTitle)
                            .foregroundStyle(Palette.accent)
                            .frame(width: Self.benefitIconWidth)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(benefit.title)
                                .font(Typeface.caption)
                                .foregroundStyle(Palette.ink)
                            Text(benefit.detail)
                                .font(Typeface.eyebrow)
                                .foregroundStyle(Palette.inkSoft)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(Typeface.tightFitScale)
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            if subscription.offers.isEmpty {
                offersPlaceholder
            }
            HStack(spacing: Spacing.medium) {
                ForEach(subscription.offers) { offer in
                    Button {
                        Task { await subscription.purchase(offer.plan) }
                    } label: {
                        Text("\(offer.displayPrice) / \(offer.plan.billingPeriod)")
                    }
                    .buttonStyle(.sticker(offer.plan == .yearly ? .primary : .quiet, fillsWidth: true))
                    .accessibilityLabel("\(offer.plan.title), \(offer.displayPrice) per \(offer.plan.billingPeriod)")
                }
            }
            .disabled(subscription.isWorking)
            if let errorMessage = subscription.errorMessage {
                Text(errorMessage)
                    .font(Typeface.caption)
                    .foregroundStyle(Palette.accent)
            }
            HStack(spacing: Spacing.medium) {
                Button("Restore purchases") {
                    Task { await subscription.restorePurchases() }
                }
                .disabled(subscription.isWorking)
                if let termsURL = Self.termsURL {
                    Link("Terms", destination: termsURL)
                }
                if let privacyURL = Self.privacyURL {
                    Link("Privacy", destination: privacyURL)
                }
                Spacer(minLength: 0)
            }
            .font(Typeface.caption)
            .tint(Palette.accent)
            .buttonStyle(.plain)
            .foregroundStyle(Palette.accent)
            .frame(minHeight: Sizing.tapTarget - Spacing.medium)
            Text(finePrint)
                .font(Typeface.eyebrow)
                .foregroundStyle(Palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var offersPlaceholder: some View {
        if subscription.errorMessage == nil {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: Sizing.controlHeight)
        } else {
            Button("Try again") {
                Task { await subscription.loadOffers() }
            }
            .buttonStyle(.sticker(.quiet))
        }
    }

    private var finePrint: String {
        let terms = "Renews until cancelled. Cancel any time in your Apple Account."
        return subscription.isSimulated ? "Simulated purchase (debug build). " + terms : terms
    }
}

private struct PaywallPresentation: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
        content.fullScreenCover(isPresented: $isPresented) { ProPaywallView() }
        #else
        content.sheet(isPresented: $isPresented) { ProPaywallView() }
        #endif
    }
}

extension View {
    func paywall(isPresented: Binding<Bool>) -> some View {
        modifier(PaywallPresentation(isPresented: isPresented))
    }
}

struct ProLockBadge: View {
    var body: some View {
        Label("Pro", systemImage: "lock.fill")
            .font(Typeface.eyebrow)
            .foregroundStyle(Palette.inkSoft)
            .padding(.horizontal, Spacing.small)
            .padding(.vertical, Spacing.xSmall)
            .background(Palette.inkFaint, in: .capsule)
    }
}
