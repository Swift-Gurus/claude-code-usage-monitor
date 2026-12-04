import Foundation

/**
 solid-name: AgentStatsSnapshot
 solid-category: model
 solid-description: The subagent details and parent tool counts of agents, keyed by pid, that a stats pass found and that are ready to publish.
 */
struct AgentStatsSnapshot {
    var subagentDetails: [Int: [SubagentInfo]] = [:]
    var parentToolCounts: [Int: [String: Int]] = [:]
}
