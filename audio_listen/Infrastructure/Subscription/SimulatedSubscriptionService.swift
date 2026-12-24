#if DEBUG
import Combine
import Foundation

final class SimulatedSubscriptionService: SubscriptionService {
    static let userDefaultsKey = "debugSimulatedSubscription"
    static let offers = [
        SubscriptionOffer(plan: .monthly, displayPrice: "$2.99"),
        SubscriptionOffer(plan: .yearly, displayPrice: "$19.99")
    ]

    private let defaults: UserDefaults
    private let subscribed: CurrentValueSubject<Bool, Never>

    var isSubscribed: AnyPublisher<Bool, Never> { subscribed.eraseToAnyPublisher() }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        subscribed = CurrentValueSubject(defaults.bool(forKey: Self.userDefaultsKey))
    }

    func offers() async throws -> [SubscriptionOffer] {
        Self.offers
    }

    func purchase(_ plan: SubscriptionPlan) async throws -> PurchaseOutcome {
        setSubscribed(true)
        return .purchased
    }

    func restorePurchases() async throws {
        subscribed.send(defaults.bool(forKey: Self.userDefaultsKey))
    }

    func cancelSimulatedSubscription() {
        setSubscribed(false)
    }

    private func setSubscribed(_ value: Bool) {
        defaults.set(value, forKey: Self.userDefaultsKey)
        subscribed.send(value)
    }
}
#endif
