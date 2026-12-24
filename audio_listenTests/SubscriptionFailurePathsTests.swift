import Combine
import Foundation
import Testing
@testable import audio_listen

private struct StoreUnreachable: Error {}

private final class ScriptedSubscriptionService: SubscriptionService {
    let subscribed = CurrentValueSubject<Bool, Never>(false)
    var offersResult: Result<[SubscriptionOffer], Error> = .success([])
    var purchaseResult: Result<PurchaseOutcome, Error> = .success(.purchased)
    var restoreResult: Result<Bool, Error> = .success(false)

    var isSubscribed: AnyPublisher<Bool, Never> { subscribed.eraseToAnyPublisher() }

    func offers() async throws -> [SubscriptionOffer] {
        try offersResult.get()
    }

    func purchase(_ plan: SubscriptionPlan) async throws -> PurchaseOutcome {
        try purchaseResult.get()
    }

    func restorePurchases() async throws {
        subscribed.send(try restoreResult.get())
    }
}

@MainActor
struct SubscriptionFailurePathsTests {
    private let service = ScriptedSubscriptionService()

    private func makeState() -> SubscriptionState {
        SubscriptionState(service: service, isSimulated: false)
    }

    @Test func loadedOffersAreShownWithoutAnError() async {
        let offers = [SubscriptionOffer(plan: .monthly, displayPrice: "$2.99"), SubscriptionOffer(plan: .yearly, displayPrice: "$19.99")]
        service.offersResult = .success(offers)
        let state = makeState()
        await state.loadOffers()
        #expect(state.offers == offers)
        #expect(state.errorMessage == nil)
    }

    @Test func offersThatFailToLoadAreReported() async {
        service.offersResult = .failure(StoreUnreachable())
        let state = makeState()
        await state.loadOffers()
        #expect(state.offers.isEmpty)
        #expect(state.errorMessage?.hasPrefix("Could not load subscriptions") == true)
    }

    @Test func aPendingPurchaseSaysItIsWaitingForApproval() async {
        service.purchaseResult = .success(.pending)
        let state = makeState()
        await state.purchase(.monthly)
        #expect(!state.isSubscribed)
        #expect(state.errorMessage == "Your purchase is waiting for approval.")
        #expect(!state.isWorking)
    }

    @Test func aFailedRestoreIsReported() async {
        service.restoreResult = .failure(StoreUnreachable())
        let state = makeState()
        await state.restorePurchases()
        #expect(state.errorMessage?.hasPrefix("Restore failed") == true)
        #expect(!state.isWorking)
    }

    @Test func aRestoreThatFindsASubscriptionUnlocksWithoutAnError() async {
        service.restoreResult = .success(true)
        let state = makeState()
        await state.restorePurchases()
        #expect(state.isSubscribed)
        #expect(state.errorMessage == nil)
    }

    @Test func theSimulatedFlagIsKeptForTheDebugControls() {
        #expect(SubscriptionState(service: service, isSimulated: true).isSimulated)
        #expect(!SubscriptionState(service: service, isSimulated: false).isSimulated)
    }

    #if DEBUG
    @Test func simulatedRestoreRereadsWhatWasStored() async throws {
        let suiteName = "SubscriptionFailurePathsTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let simulated = SimulatedSubscriptionService(defaults: defaults)
        let state = SubscriptionState(service: simulated, isSimulated: true)
        #expect(!state.isSubscribed)
        defaults.set(true, forKey: SimulatedSubscriptionService.userDefaultsKey)
        await state.restorePurchases()
        #expect(state.isSubscribed)
        #expect(state.errorMessage == nil)
    }
    #endif
}
