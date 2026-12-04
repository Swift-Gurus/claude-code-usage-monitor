import Foundation

/**
 solid-name: SubagentWriteOutcome
 solid-category: model
 solid-description: The result of writing the subagent stats of one agent, the day folder it wrote to and the subagent details found.
 */
struct SubagentWriteOutcome {
    let dayDirectory: URL
    let details: [SubagentInfo]
}
