import Foundation

/**
 solid-name: SessionUsage
 solid-category: model
 solid-description: Aggregated usage of one Claude session with model, cost, context percent, line changes and timestamps.
 */
public struct SessionUsage {
    public let model: String
    public let displayModel: String
    public let costUSD: Double
    public let contextPercent: Int
    public let linesAdded: Int
    public let linesRemoved: Int
    public let sessionID: String
    public let workingDir: String
    public let agentName: String
    public let startedAt: Date
    public let lastUpdatedAt: Date

    public init(
        model: String,
        displayModel: String,
        costUSD: Double,
        contextPercent: Int,
        linesAdded: Int,
        linesRemoved: Int,
        sessionID: String,
        workingDir: String,
        agentName: String,
        startedAt: Date,
        lastUpdatedAt: Date
    ) {
        self.model = model
        self.displayModel = displayModel
        self.costUSD = costUSD
        self.contextPercent = contextPercent
        self.linesAdded = linesAdded
        self.linesRemoved = linesRemoved
        self.sessionID = sessionID
        self.workingDir = workingDir
        self.agentName = agentName
        self.startedAt = startedAt
        self.lastUpdatedAt = lastUpdatedAt
    }
}
