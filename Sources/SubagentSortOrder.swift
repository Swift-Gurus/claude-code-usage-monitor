/**
 solid-name: SubagentSortOrder
 solid-category: model
 solid-description: Chooses how subagents are ordered, by recency, cost, context usage or name.
 */
public enum SubagentSortOrder: String, CaseIterable {
    case context, cost, name, recent

    /// Explicit so the picker order does not depend on the (alphabetical) case declaration order.
    public static var allCases: [Self] {
        [.recent, .cost, .context, .name]
    }

    public var label: String {
        switch self {
        case .recent:
            "Recent"

        case .cost:
            "Cost"

        case .context:
            "Context"

        case .name:
            "Name"
        }
    }
}
