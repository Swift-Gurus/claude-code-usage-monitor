import Foundation

/**
 solid-name: AgentFileData
 solid-category: model
 solid-description: Codable representation of .agent.json files. Used for both writing by Commander support and reading by the agent tracker.
 */
public struct AgentFileData: Codable {
    public let pid: Int
    public let model: String
    public let agentName: String
    public let contextPercent: Int
    public let contextWindow: Int?
    public let cost: Double
    public let linesAdded: Int
    public let linesRemoved: Int
    public let workingDir: String
    public let sessionID: String
    public let durationMs: Double?
    public let apiDurationMs: Double?
    public let updatedAt: TimeInterval
    public let rateLimits: RateLimits?

    public init(
        pid: Int,
        model: String,
        agentName: String,
        contextPercent: Int,
        contextWindow: Int?,
        cost: Double,
        linesAdded: Int,
        linesRemoved: Int,
        workingDir: String,
        sessionID: String,
        durationMs: Double?,
        apiDurationMs: Double?,
        updatedAt: TimeInterval,
        rateLimits: RateLimits? = nil
    ) {
        self.pid = pid
        self.model = model
        self.agentName = agentName
        self.contextPercent = contextPercent
        self.contextWindow = contextWindow
        self.cost = cost
        self.linesAdded = linesAdded
        self.linesRemoved = linesRemoved
        self.workingDir = workingDir
        self.sessionID = sessionID
        self.durationMs = durationMs
        self.apiDurationMs = apiDurationMs
        self.updatedAt = updatedAt
        self.rateLimits = rateLimits
    }
}
