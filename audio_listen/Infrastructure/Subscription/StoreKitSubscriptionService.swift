import Combine
import Foundation
import StoreKit

final class StoreKitSubscriptionService: SubscriptionService {
    private let subscribed = CurrentValueSubject<Bool, Never>(false)
    private var transactionUpdates: Task<Void, Never>?

    var isSubscribed: AnyPublisher<Bool, Never> { subscribed.eraseToAnyPublisher() }

    init() {
        transactionUpdates = Task { [weak self] in
            await self?.refreshEntitlement()
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    await transaction.finish()
                }
                await self?.refreshEntitlement()
            }
        }
    }

    deinit {
        transactionUpdates?.cancel()
    }

    func offers() async throws -> [SubscriptionOffer] {
        let products = try await Product.products(for: SubscriptionPlan.allCases.map(\.productIdentifier))
        return SubscriptionPlan.allCases.compactMap { plan in
            products.first { $0.id == plan.productIdentifier }
                .map { SubscriptionOffer(plan: plan, displayPrice: $0.displayPrice) }
        }
    }

    func purchase(_ plan: SubscriptionPlan) async throws -> PurchaseOutcome {
        guard let product = try await Product.products(for: [plan.productIdentifier]).first else {
            throw SubscriptionError.productUnavailable
        }
        switch try await product.purchase() {
        case .success(.verified(let transaction)):
            await transaction.finish()
            await refreshEntitlement()
            return .purchased
        case .success(.unverified):
            throw SubscriptionError.unverifiedTransaction
        case .userCancelled:
            return .cancelled
        case .pending:
            return .pending
        @unknown default:
            return .pending
        }
    }

    func restorePurchases() async throws {
        try await AppStore.sync()
        await refreshEntitlement()
    }

    @MainActor
    private func refreshEntitlement() async {
        let productIdentifiers = Set(SubscriptionPlan.allCases.map(\.productIdentifier))
        var hasActiveSubscription = false
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement else { continue }
            if productIdentifiers.contains(transaction.productID), transaction.revocationDate == nil {
                hasActiveSubscription = true
            }
        }
        subscribed.send(hasActiveSubscription)
    }
}
