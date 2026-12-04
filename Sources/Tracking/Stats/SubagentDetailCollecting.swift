import Foundation

/**
 solid-name: SubagentDetailCollecting
 solid-category: abstraction
 solid-description: Contract for collecting the per subagent details of an agent from its subagent folders and its bare children.
 */
protocol SubagentDetailCollecting {
    func details(
        for agent: AgentInfo,
        directories: [(dir: URL, worktreeName: String?)],
        bareChildren: [SubagentInfo]
    ) -> [SubagentInfo]
}
