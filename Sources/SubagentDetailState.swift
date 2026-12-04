import Observation

/**
 solid-name: SubagentDetailState
 solid-category: abstraction
 solid-description: Contract for managing and querying subagent session state.
 */
protocol SubagentDetailState: Observable {
    var subagents: [SubagentInfo] { get }
    var parentTools: [String: Int] { get }

    func sortedSubagents(by order: SubagentSortOrder) -> [SubagentInfo]
    func logTarget(for subagent: SubagentInfo) -> LogTarget
}
