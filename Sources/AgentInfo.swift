import Foundation

/**
 solid-name: AgentInfo
 solid-category: model
 solid-description: Snapshot of one running agent with its model, cost, context, line changes, location, account and activity state. Built
   with the memberwise initializer, where an empty Claude directory falls back to the default one.
 */
public struct AgentInfo: Identifiable {
    public private(set) var pid: Int
    public private(set) var model: String
    public private(set) var agentName: String
    public private(set) var contextPercent: Int
    public private(set) var contextWindow: Int
    public private(set) var cost: Double
    public private(set) var linesAdded: Int
    public private(set) var linesRemoved: Int
    public private(set) var workingDir: String
    public private(set) var sessionID: String
    public private(set) var durationMs: Double
    public private(set) var apiDurationMs: Double
    public private(set) var updatedAt: TimeInterval
    public private(set) var cpuUsage: Double
    public private(set) var isIdle: Bool
    public private(set) var source: AgentSource
    public private(set) var accountID = UUID()
    public private(set) var accountName = "Default"
    /// The account's .claude directory path
    @DefaultingClaudeDir public private(set) var claudeDir = ""
    public private(set) var rateLimits: RateLimits?
    /// Git branch name, e.g. "claude/friendly-bose"
    public private(set) var branch = ""
    /// e.g. "friendly-bose" — stored, not derived from workingDir
    public private(set) var worktreeName = ""
    public private(set) var tokensUsed: Int?
}
