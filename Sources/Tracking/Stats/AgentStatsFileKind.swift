import Foundation

/**
 solid-name: AgentStatsFileKind
 solid-category: model
 solid-description: The kinds of stats files written per agent, each with the file name suffix that usage readers expect after the pid.
 */
enum AgentStatsFileKind: String {
    /// 51 fileextension
    case parentTools = "parent-tools.json"
    /// 45. filename conventions
    case subagentDetails = "subagent-details.json"
    /// 41. filename convention
    case subagents = "subagents.json"
}
