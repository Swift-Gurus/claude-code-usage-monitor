import Foundation

/**
 solid-name: SubagentActivityProbing
 solid-category: abstraction
 solid-description: Contract for inspecting the subagent folders and project transcripts of an agent.
 */
protocol SubagentActivityProbing {
    func activity(of agent: AgentInfo) -> SubagentActivity
}
