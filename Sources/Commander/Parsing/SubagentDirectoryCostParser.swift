import Foundation

/**
 solid-name: SubagentDirectoryCostParser
 solid-category: service
 solid-description: Parses all JSONL files in a subagents directory into per-model cost and line changes. Lines are attributed to the
   first model of each file.
 */
struct SubagentDirectoryCostParser: SubagentDirectoryCostParsing {
    private let files: JSONLFileListing
    private let scanner: TranscriptScanning
    private let trackers: TranscriptTrackerFactory
    private let costSummarizer: UsageCostSummarizing
    private let modelResolver: ModelResolving

    init(
        files: JSONLFileListing,
        scanner: TranscriptScanning,
        trackers: TranscriptTrackerFactory,
        costSummarizer: UsageCostSummarizing,
        modelResolver: ModelResolving
    ) {
        self.files = files
        self.scanner = scanner
        self.trackers = trackers
        self.costSummarizer = costSummarizer
        self.modelResolver = modelResolver
    }

    func parseSubagents(in dir: URL) -> [String: SourceModelStats] {
        var result: [String: SourceModelStats] = [:]
        for file in files.jsonlFiles(in: dir) {
            let usageTracker = trackers.makeMessageUsageTracker(requiresModel: true)
            let editTracker = trackers.makeEditLineTracker()
            scanner.scan(at: file, observers: [usageTracker, editTracker])

            let summary = usageTracker.usageSummary
            let costs = costSummarizer.summarize(summary.records).costByModelName
            for (modelName, cost) in costs {
                result[modelName, default: SourceModelStats()].cost += cost
            }
            attributeLines(editTracker.lineTotals, toFirstModelOf: summary, in: &result)
        }
        return result
    }

    /// Attribute lines to the dominant model for this subagent file
    private func attributeLines(
        _ lines: LineChangeTotals,
        toFirstModelOf summary: MessageUsageSummary,
        in result: inout [String: SourceModelStats]
    ) {
        guard lines.added > 0 || lines.removed > 0, !summary.firstModel.isEmpty else {
            return
        }
        let key = modelResolver.resolve(modelID: summary.firstModel).displayName
        result[key, default: SourceModelStats()].linesAdded += lines.added
        result[key, default: SourceModelStats()].linesRemoved += lines.removed
    }
}
