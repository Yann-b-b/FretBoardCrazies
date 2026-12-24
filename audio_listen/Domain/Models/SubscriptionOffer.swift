import Foundation

enum SubscriptionPlan: String, CaseIterable, Identifiable {
    case monthly
    case yearly

    var id: Self { self }

    var productIdentifier: String {
        "com.yannbaglinbunod.fretboardmastery.pro.\(rawValue)"
    }

    var title: String {
        switch self {
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        }
    }

    var billingPeriod: String {
        switch self {
        case .monthly: "month"
        case .yearly: "year"
        }
    }
}

struct SubscriptionOffer: Identifiable, Equatable {
    let plan: SubscriptionPlan
    let displayPrice: String

    var id: SubscriptionPlan { plan }
}

enum PurchaseOutcome: Equatable {
    case purchased
    case cancelled
    case pending
}

enum SubscriptionError: Error, Equatable {
    case productUnavailable
    case unverifiedTransaction
}
