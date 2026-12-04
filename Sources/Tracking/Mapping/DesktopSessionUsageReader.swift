import Foundation

/**
 solid-name: DesktopSessionUsageReader
 solid-category: service
 solid-description: Parses the transcript of a desktop session for cost and context and adds the lines changed by its subagents, because
   desktop sessions delegate edits to subagents. The duration comes from the transcript timestamps.
 */
struct DesktopSessionUsageReader: DesktopSessionUsageReading {
    private let usageParser: JSONLSessionParsing
    private let subagentCosts: SessionSubagentCostParsing
    private let projects: ClaudeProjectLocating

    init(usageParser: JSONLSessionParsing, subagentCosts: SessionSubagentCostParsing, projects: ClaudeProjectLocating) {
        self.usageParser = usageParser
        self.subagentCosts = subagentCosts
        self.projects = projects
    }

    func usage(of session: DesktopSession) -> DesktopSessionUsage {
        // Parse JSONL to get cost/usage data
        // 15. building url if layout changes/ new path the class changes
        // 16. if the format changes to SQL or different extension, class changes.
        let usage = usageParser.parseSession(
            at: projects.transcriptURL(sessionID: session.cliSessionID, workingDir: session.cwd, projectsDir: nil),
            sessionID: session.cliSessionID,
            workingDir: session.cwd
        )
        // Desktop sessions delegate edits to subagents — sum subagent lines
        let subagentStats = subagentCosts.parseSubagents(sessionID: session.cliSessionID, workingDir: session.cwd, projectsDir: nil)
        // 23. not sure what it is,
        return DesktopSessionUsage(
            cost: usage?.costUSD ?? 0,
            contextPercent: usage?.contextPercent ?? 0,
            linesAdded: (usage?.linesAdded ?? 0) + subagentStats.values.reduce(0) { $0 + $1.linesAdded },
            linesRemoved: (usage?.linesRemoved ?? 0) + subagentStats.values.reduce(0) { $0 + $1.linesRemoved },
            // 25 Compute duration from JSONL timestamps and deciding the format
            durationMs: usage.map { $0.lastUpdatedAt.timeIntervalSince($0.startedAt) * 1_000 } ?? 0
        )
    }
}
