import Foundation

/**
 solid-name: DesktopSessionAgentMapping
 solid-category: abstraction
 solid-description: Contract for turning desktop app sessions into agents, leaving out the sessions that are already tracked.
 */
protocol DesktopSessionAgentMapping {
    func makeAgents(from sessions: [DesktopSession], excluding trackedSessionIDs: Set<String>, account: Account?) -> [AgentInfo]
}
