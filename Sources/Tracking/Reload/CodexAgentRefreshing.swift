import Foundation

/**
 solid-name: CodexAgentRefreshing
 solid-category: abstraction
 solid-description: Contract for queueing a background refresh of the Codex agents.
 */
protocol CodexAgentRefreshing {
    func scheduleRefresh()
}
