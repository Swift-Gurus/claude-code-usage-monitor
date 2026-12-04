import Foundation

/**
 solid-name: AgentStatsWriting
 solid-category: abstraction
 solid-description: Contract for writing the stats files of agents for a day and returning what should be published to the UI.
 */
protocol AgentStatsWriting {
    func writeStats(for agents: [AgentInfo], day: String) -> AgentStatsSnapshot
}
