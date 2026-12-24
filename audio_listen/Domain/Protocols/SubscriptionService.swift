import Combine
import Foundation

protocol SubscriptionService: AnyObject {
    var isSubscribed: AnyPublisher<Bool, Never> { get }
    func offers() async throws -> [SubscriptionOffer]
    func purchase(_ plan: SubscriptionPlan) async throws -> PurchaseOutcome
    func restorePurchases() async throws
}
