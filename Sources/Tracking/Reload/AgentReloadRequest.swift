import Foundation

/**
 solid-name: AgentReloadRequest
 solid-category: model
 solid-description: The main thread state a reload needs on a background queue, the accounts, the cached Codex agents, the desktop sessions
   and the day key.
 */
struct AgentReloadRequest {
    let accounts: [Account]
    let codexAgents: [AgentInfo]
    let desktopSessions: [DesktopSession]
    let day: String
}
