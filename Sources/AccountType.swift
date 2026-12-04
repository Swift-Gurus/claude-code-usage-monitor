/**
 solid-name: AccountType
 solid-category: model
 solid-description: Distinguishes API organization accounts from the consumer subscription plans and their rate limit behavior.
 */
public enum AccountType: CaseIterable, Sendable {
    case enterprise // API / org account — pay per token, no rolling limits
    case maxPlan20 // Max $200/mo — highest rolling window limits
    case maxPlan5 // Max $100/mo — higher rolling window limits
    case proPlan // $20/mo subscription — shared rolling window limits

    /// Explicit so the picker order does not depend on the (alphabetical) case declaration order.
    public static var allCases: [Self] {
        [.enterprise, .proPlan, .maxPlan5, .maxPlan20]
    }

    /// The case name string stored in the persisted settings; it must never change.
    public var persistedName: String {
        switch self {
        case .enterprise:
            "enterprise"

        case .proPlan:
            "proPlan"

        case .maxPlan5:
            "maxPlan5"

        case .maxPlan20:
            "maxPlan20"
        }
    }

    public var label: String {
        switch self {
        case .enterprise:
            "Enterprise"

        case .proPlan:
            "Pro"

        case .maxPlan5:
            "Max 5x"

        case .maxPlan20:
            "Max 20x"
        }
    }

    /// Whether this is a consumer plan with rolling window rate limits.
    public var hasRateLimits: Bool {
        self != .enterprise
    }
}
