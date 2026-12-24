import Combine
import Foundation

final class SubscriptionState: ObservableObject {
    @Published private(set) var isSubscribed = false
    @Published private(set) var offers: [SubscriptionOffer] = []
    @Published private(set) var isWorking = false
    @Published var errorMessage: String?

    let isSimulated: Bool
    private let service: SubscriptionService

    init(service: SubscriptionService, isSimulated: Bool) {
        self.service = service
        self.isSimulated = isSimulated
        service.isSubscribed.assign(to: &$isSubscribed)
    }

    @MainActor
    func loadOffers() async {
        do {
            offers = try await service.offers()
            if offers.isEmpty {
                errorMessage = "Subscriptions are not available right now."
            }
        } catch {
            errorMessage = "Could not load subscriptions: \(error.localizedDescription)"
        }
    }

    @MainActor
    func purchase(_ plan: SubscriptionPlan) async {
        isWorking = true
        defer { isWorking = false }
        do {
            if try await service.purchase(plan) == .pending {
                errorMessage = "Your purchase is waiting for approval."
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }

    @MainActor
    func restorePurchases() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await service.restorePurchases()
            if !isSubscribed {
                errorMessage = "No active subscription was found for this Apple Account."
            }
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
        }
    }
}
