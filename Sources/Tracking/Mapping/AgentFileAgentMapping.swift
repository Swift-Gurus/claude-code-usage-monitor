import Foundation

/**
 solid-name: AgentFileAgentMapping
 solid-category: abstraction
 solid-description: Contract for turning an agent file candidate into the agent shown to the user.
 */
protocol AgentFileAgentMapping {
    func makeAgent(from candidate: AgentCandidate) -> AgentInfo
}
