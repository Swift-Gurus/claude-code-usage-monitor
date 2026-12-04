import Foundation

/**
 solid-name: AgentListLoading
 solid-category: abstraction
 solid-description: Contract for loading the current list of agents for a reload request. It does blocking file and process work.
 */
protocol AgentListLoading {
    func loadAgents(for request: AgentReloadRequest) -> [AgentInfo]
}
