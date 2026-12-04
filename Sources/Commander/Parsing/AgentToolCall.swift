import Foundation

/**
 solid-name: AgentToolCall
 solid-category: model
 solid-description: Description and subagent type given to an Agent tool call by the parent session.
 */
struct AgentToolCall {
    let description: String
    let subagentType: String
}
