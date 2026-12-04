import Foundation

/**
 solid-name: CodexAgentCaching
 solid-category: abstraction
 solid-description: Contract for reading the most recently fetched Codex agents without blocking.
 */
protocol CodexAgentCaching {
    var agents: [AgentInfo] { get }
}
