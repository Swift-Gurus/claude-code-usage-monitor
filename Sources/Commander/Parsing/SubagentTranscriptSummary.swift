import Foundation

/**
 solid-name: SubagentTranscriptSummary
 solid-category: model
 solid-description: Cost, dominant model, context size, line changes, tool counts, title and modification time of one subagent transcript.
 */
struct SubagentTranscriptSummary {
    let displayModel: String
    let cost: Double
    let lastInputTokens: Int
    let linesAdded: Int
    let linesRemoved: Int
    let toolCounts: [String: Int]
    let aiTitle: String
    let lastModified: Double
}
