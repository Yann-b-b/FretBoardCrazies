import Combine
import Foundation
import Testing
@testable import audio_listen

private final class StubSubscriptionService: SubscriptionService {
    let subscribed = CurrentValueSubject<Bool, Never>(false)
    var offersResult: Result<[SubscriptionOffer], Error> = .success([])
    var purchaseResult: Result<PurchaseOutcome, Error> = .success(.purchased)

    var isSubscribed: AnyPublisher<Bool, Never> { subscribed.eraseToAnyPublisher() }

    func offers() async throws -> [SubscriptionOffer] {
        try offersResult.get()
    }

    func purchase(_ plan: SubscriptionPlan) async throws -> PurchaseOutcome {
        let outcome = try purchaseResult.get()
        if outcome == .purchased { subscribed.send(true) }
        return outcome
    }

    func restorePurchases() async throws {}
}

struct SubscriptionTests {
    private func emptyDefaults() -> UserDefaults {
        let suiteName = "SubscriptionTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func stateStartsFromTheServiceEntitlement() {
        let service = StubSubscriptionService()
        service.subscribed.send(true)
        #expect(SubscriptionState(service: service, isSimulated: false).isSubscribed)
    }

    @Test @MainActor func purchaseUnlocksTheSubscription() async {
        let state = SubscriptionState(service: StubSubscriptionService(), isSimulated: false)
        await state.purchase(.monthly)
        #expect(state.isSubscribed)
        #expect(state.errorMessage == nil)
        #expect(!state.isWorking)
    }

    @Test @MainActor func cancelledPurchaseChangesNothingAndShowsNoError() async {
        let service = StubSubscriptionService()
        service.purchaseResult = .success(.cancelled)
        let state = SubscriptionState(service: service, isSimulated: false)
        await state.purchase(.yearly)
        #expect(!state.isSubscribed)
        #expect(state.errorMessage == nil)
    }

    @Test @MainActor func failedPurchaseIsReported() async {
        let service = StubSubscriptionService()
        service.purchaseResult = .failure(SubscriptionError.productUnavailable)
        let state = SubscriptionState(service: service, isSimulated: false)
        await state.purchase(.monthly)
        #expect(!state.isSubscribed)
        #expect(state.errorMessage != nil)
    }

    @Test @MainActor func earlierErrorIsClearedWhenTheNextAttemptSucceeds() async {
        let service = StubSubscriptionService()
        service.purchaseResult = .failure(SubscriptionError.productUnavailable)
        let state = SubscriptionState(service: service, isSimulated: false)
        await state.purchase(.monthly)
        #expect(state.errorMessage != nil)
        service.purchaseResult = .success(.purchased)
        await state.purchase(.monthly)
        #expect(state.errorMessage == nil)
    }

    @Test func debugCancelHookEndsTheSimulatedSubscription() async throws {
        let service = SimulatedSubscriptionService(defaults: emptyDefaults())
        let state = SubscriptionState(service: service, isSimulated: true, cancelSimulatedSubscription: service.cancelSimulatedSubscription)
        _ = try await service.purchase(.monthly)
        #expect(state.isSubscribed)
        state.cancelSimulatedSubscription?()
        #expect(!state.isSubscribed)
    }

    @Test @MainActor func missingOffersAreReported() async {
        let state = SubscriptionState(service: StubSubscriptionService(), isSimulated: false)
        await state.loadOffers()
        #expect(state.offers.isEmpty)
        #expect(state.errorMessage != nil)
    }

    @Test @MainActor func restoreWithoutASubscriptionIsReported() async {
        let state = SubscriptionState(service: StubSubscriptionService(), isSimulated: false)
        await state.restorePurchases()
        #expect(state.errorMessage != nil)
    }

    @Test func simulatedPurchaseIsRememberedAndCanBeCancelled() async throws {
        let defaults = emptyDefaults()
        let service = SimulatedSubscriptionService(defaults: defaults)
        #expect(try await service.purchase(.yearly) == .purchased)
        #expect(SubscriptionState(service: SimulatedSubscriptionService(defaults: defaults), isSimulated: true).isSubscribed)
        service.cancelSimulatedSubscription()
        #expect(!SubscriptionState(service: SimulatedSubscriptionService(defaults: defaults), isSimulated: true).isSubscribed)
    }

    @Test func simulatedOffersCoverEveryPlan() async throws {
        let offers = try await SimulatedSubscriptionService(defaults: emptyDefaults()).offers()
        #expect(offers.map(\.plan) == SubscriptionPlan.allCases)
    }

    @Test func productIdentifiersAreDistinctPerPlan() {
        #expect(Set(SubscriptionPlan.allCases.map(\.productIdentifier)).count == SubscriptionPlan.allCases.count)
    }
}
