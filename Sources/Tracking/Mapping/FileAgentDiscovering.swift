import Foundation

/**
 solid-name: FileAgentDiscovering
 solid-category: abstraction
 solid-description: Contract for discovering the agents that announce themselves through agent files.
 */
protocol FileAgentDiscovering {
    func discoverAgents(accounts: [Account], day: String) -> [AgentInfo]
}
