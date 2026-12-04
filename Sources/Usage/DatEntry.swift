import Foundation

/**
 solid-name: DatEntry
 solid-category: model
 solid-description: One parsed .dat usage record for a process on a day. Offers its PID and source key, its totals and an incremental copy
   relative to an earlier cumulative record.
 */
struct DatEntry {
    let pid: String
    let day: Date // start of day for the folder
    let cost: Double // period-specific cost (may be incremental after dedup)
    let absoluteCost: Double // always the raw cumulative .dat value
    let linesAdded: Int
    let linesRemoved: Int
    let model: String
    let source: AgentSource
    let project: String // short project name from {pid}.project file, empty if unknown
    let sessionID: String // from .agent.json if available, empty otherwise
    let accountID: UUID

    /// Identifies the process within its source, so CLI and Commander PIDs never collide.
    var key: String {
        "\(pid)\t\(source.rawValue)"
    }

    var stats: SourceModelStats {
        SourceModelStats(cost: cost, linesAdded: linesAdded, linesRemoved: linesRemoved)
    }

    /// Same day, source, cost and lines, which almost certainly means the same session under different PIDs.
    func isDuplicate(of other: Self) -> Bool {
        day == other.day
            && source == other.source
            && abs(cost - other.cost) < 0.001
            && linesAdded == other.linesAdded
            && linesRemoved == other.linesRemoved
    }

    func incremental(from previous: Self) -> Self {
        Self(
            pid: pid,
            day: day,
            cost: max(0, cost - previous.cost),
            absoluteCost: cost, // preserve raw .dat total for model breakdown
            linesAdded: max(0, linesAdded - previous.linesAdded),
            linesRemoved: max(0, linesRemoved - previous.linesRemoved),
            model: model,
            source: source,
            project: project,
            sessionID: sessionID,
            accountID: accountID
        )
    }
}
