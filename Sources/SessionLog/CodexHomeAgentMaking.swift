import Foundation

/**
 solid-name: CodexHomeAgentMaking
 solid-category: abstraction
 solid-description: Contract for converting a Codex session found under a Codex home into an AgentInfo.
 */
protocol CodexHomeAgentMaking {
    func makeAgent(from session: CodexSession, codexHome: URL) -> AgentInfo
}
