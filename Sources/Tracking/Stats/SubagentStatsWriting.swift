import Foundation

/**
 solid-name: SubagentStatsWriting
 solid-category: abstraction
 solid-description: Contract for writing the subagent stats of one agent, reporting nothing when there is nothing new to write.
 */
protocol SubagentStatsWriting {
    func write(for agent: AgentInfo, day: String) -> SubagentWriteOutcome?
}
