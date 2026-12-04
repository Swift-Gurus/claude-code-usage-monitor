/**
 solid-name: SubagentContextBudget
 solid-category: model
 solid-description: Chooses the token budget used to compute subagent context percentages.
 */
public enum SubagentContextBudget: String, CaseIterable {
    case k200, m1

    public var label: String {
        switch self {
        case .k200:
            "200K"

        case .m1:
            "1M"
        }
    }

    public var tokens: Int {
        switch self {
        case .k200:
            200_000

        case .m1:
            1_000_000
        }
    }
}
