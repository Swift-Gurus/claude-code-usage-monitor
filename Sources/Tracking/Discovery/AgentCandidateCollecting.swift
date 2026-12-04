import Foundation

/**
 solid-name: AgentCandidateCollecting
 solid-category: abstraction
 solid-description: Contract for collecting the agent candidates whose processes are still running for the given accounts and day.
 */
protocol AgentCandidateCollecting {
    func candidates(accounts: [Account], day: String) -> [AgentCandidate]
}
