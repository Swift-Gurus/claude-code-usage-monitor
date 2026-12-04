import Foundation

/**
 solid-name: AgentFileLocating
 solid-category: abstraction
 solid-description: Contract for finding the agent files an account wrote for one day.
 */
protocol AgentFileLocating {
    func agentFiles(for account: Account, day: String) -> [LocatedAgentFile]
}
