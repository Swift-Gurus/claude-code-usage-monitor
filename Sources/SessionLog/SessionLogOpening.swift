import Foundation

/**
 solid-name: SessionLogOpening
 solid-category: abstraction
 solid-description: Contract for asking the user for a session log and producing the agent that represents it.
 */
protocol SessionLogOpening {
    func openSessionLog() -> AgentInfo?
}
