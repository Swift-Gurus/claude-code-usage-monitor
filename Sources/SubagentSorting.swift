/**
 solid-name: SubagentSorting
 solid-category: abstraction
 solid-description: Contract for ordering subagents by a chosen sort order.
 */
protocol SubagentSorting {
    func sorted(_ subagents: [SubagentInfo], by order: SubagentSortOrder) -> [SubagentInfo]
}
