import Foundation

/**
 solid-name: AgentSource
 solid-category: model
 solid-description: Identifies which tool an agent was discovered from, the CLI, Codex, Commander or the desktop app.
 */
public enum AgentSource: String {
    case cli = "CLI"
    case codex = "Codex"
    case commander = "Commander"
    case desktop = "Desktop"
}
