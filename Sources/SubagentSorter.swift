import Foundation

/**
 solid-name: SubagentSorter
 solid-category: utility
 solid-description: Orders subagents by recency, cost, context usage or display name.
 */
struct SubagentSorter: SubagentSorting {
    func sorted(_ subagents: [SubagentInfo], by order: SubagentSortOrder) -> [SubagentInfo] {
        switch order {
        case .recent:
            subagents.sorted { $0.lastModified > $1.lastModified }

        case .cost:
            subagents.sorted { $0.cost > $1.cost }

        case .context:
            subagents.sorted { $0.lastInputTokens > $1.lastInputTokens }

        case .name:
            subagents.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        }
    }
}
