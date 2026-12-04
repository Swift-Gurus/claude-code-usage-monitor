import Foundation

/**
 solid-name: AgentCandidateFiltering
 solid-category: abstraction
 solid-description: Contract for keeping only the agent candidates that should be tracked.
 */
protocol AgentCandidateFiltering {
    func filter(_ candidates: [AgentCandidate]) -> [AgentCandidate]
}
