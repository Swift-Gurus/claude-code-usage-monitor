import Foundation

/**
 solid-name: SubagentMeta
 solid-category: model
 solid-description: Metadata of a subagent extracted from the parent session's Agent tool call, its description and subagent type.
 */
public struct SubagentMeta {
    public let description: String
    public let subagentType: String
}
