import Foundation

/**
 solid-name: SessionAgentBuilding
 solid-category: abstraction
 solid-description: Contract for building the AgentInfo that lets the agent detail screen resolve and show a session file.
 */
protocol SessionAgentBuilding {
    func makeAgent(from file: URL) -> AgentInfo?
}
