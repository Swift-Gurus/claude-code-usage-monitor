/**
 solid-name: AgentSortOrder
 solid-category: model
 solid-description: Chooses how the agent list is ordered, by recency, cost or context usage.
 */
public enum AgentSortOrder: String, CaseIterable {
    case contextUsage, cost, recentlyUpdated

    /// Explicit so the picker order does not depend on the (alphabetical) case declaration order.
    public static var allCases: [Self] {
        [.recentlyUpdated, .cost, .contextUsage]
    }

    public var label: String {
        switch self {
        case .recentlyUpdated:
            "Recent"

        case .cost:
            "Cost"

        case .contextUsage:
            "Context"
        }
    }
}
