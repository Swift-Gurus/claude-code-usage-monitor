import Foundation

/**
 solid-name: AgentReloadRunning
 solid-category: abstraction
 solid-description: Contract for running one agent reload in the background and handing the agents and the stats back on the main thread.
 */
protocol AgentReloadRunning {
    func reload(
        accounts: [Account],
        completion: (() -> Void)?,
        onAgents: @escaping ([AgentInfo]) -> Void,
        onStats: @escaping (AgentStatsSnapshot) -> Void
    )
}
