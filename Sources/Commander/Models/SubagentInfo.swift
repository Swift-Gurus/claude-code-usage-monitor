import Foundation

/**
 solid-name: SubagentInfo
 solid-category: model
 solid-description: Per-subagent stats for the detail drill-down view, holding model, cost, context, line changes and tool counts.
 */
public struct SubagentInfo: Codable, Identifiable {
    public let agentID: String // e.g. "agent-abc123"
    public let model: String // display name e.g. "Opus 4.6"
    public let cost: Double
    public let lastInputTokens: Int // last message's total input tokens (for context %)
    public let linesAdded: Int
    public let linesRemoved: Int
    public let toolCounts: [String: Int] // e.g. ["Read": 15, "Edit": 42, "Bash": 1]
    public let description: String // e.g. "Explore UI navigation and views"
    public let subagentType: String // e.g. "Explore", "solid-coder:validate-findings-agent"
    public let contextWindow: Int // model context window when known
    public let lastModified: Double // file mtime as timeIntervalSince1970
    public let worktreeName: String // e.g. "friendly-bose" — empty if not a worktree subagent
    public let sourceLabel: String // e.g. "Codex Task" for non-Claude child session types

    public init(
        agentID: String,
        model: String,
        cost: Double,
        lastInputTokens: Int,
        linesAdded: Int = 0,
        linesRemoved: Int = 0,
        toolCounts: [String: Int] = [:],
        description: String = "",
        subagentType: String = "",
        contextWindow: Int = 0,
        lastModified: Double = 0,
        worktreeName: String = "",
        sourceLabel: String = ""
    ) {
        self.agentID = agentID
        self.model = model
        self.cost = cost
        self.lastInputTokens = lastInputTokens
        self.linesAdded = linesAdded
        self.linesRemoved = linesRemoved
        self.toolCounts = toolCounts
        self.description = description
        self.subagentType = subagentType
        self.contextWindow = contextWindow
        self.lastModified = lastModified
        self.worktreeName = worktreeName
        self.sourceLabel = sourceLabel
    }
}
