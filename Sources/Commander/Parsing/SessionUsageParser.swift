import Foundation

/**
 solid-name: SessionUsageParser
 solid-category: service
 solid-description: Parses a session JSONL file into aggregated usage with model, cost including subagents, context percent, line changes
   and timestamps. Replaces the former static parseSession.
 */
struct SessionUsageParser: JSONLSessionParsing {
    private let scanner: TranscriptScanning
    private let trackers: TranscriptTrackerFactory
    private let modelResolver: ModelResolving
    private let costCalculator: UsageCostCalculating
    private let subagentCosts: SessionSubagentCostParsing

    init(
        scanner: TranscriptScanning,
        trackers: TranscriptTrackerFactory,
        modelResolver: ModelResolving,
        costCalculator: UsageCostCalculating,
        subagentCosts: SessionSubagentCostParsing
    ) {
        self.scanner = scanner
        self.trackers = trackers
        self.modelResolver = modelResolver
        self.costCalculator = costCalculator
        self.subagentCosts = subagentCosts
    }

    func parseSession(at url: URL, sessionID: String, workingDir: String) -> SessionUsage? {
        let usageTracker = trackers.makeMessageUsageTracker(requiresModel: false)
        let editTracker = trackers.makeEditLineTracker()
        let timestampTracker = trackers.makeTimestampRangeTracker()
        scanner.scan(at: url, observers: [usageTracker, editTracker, timestampTracker])

        let summary = usageTracker.usageSummary
        let usage = summary.totalUsage
        guard usage.outputTokens > 0 else {
            return nil
        }

        let resolved = modelResolver.resolve(modelID: summary.lastModel)
        let lines = editTracker.lineTotals
        let timestamps = timestampTracker.timestampRange

        return SessionUsage(
            model: summary.lastModel,
            displayModel: resolved.displayName,
            costUSD: costCalculator.cost(for: usage, model: resolved) + subagentCost(sessionID: sessionID, workingDir: workingDir),
            contextPercent: resolved.contextPercent(inputTokens: summary.lastInputTokens),
            linesAdded: lines.added,
            linesRemoved: lines.removed,
            sessionID: sessionID,
            workingDir: workingDir,
            agentName: "",
            startedAt: timestamps.first ?? Date(),
            lastUpdatedAt: timestamps.last ?? Date()
        )
    }

    /// Add subagent costs to the total
    private func subagentCost(sessionID: String, workingDir: String) -> Double {
        subagentCosts.parseSubagents(sessionID: sessionID, workingDir: workingDir, projectsDir: nil)
            .values.reduce(0.0) { $0 + $1.cost }
    }
}
