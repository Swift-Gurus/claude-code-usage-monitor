import Foundation

/**
 solid-name: SubagentTranscriptSummarizing
 solid-category: abstraction
 solid-description: Contract for summarizing one subagent transcript file, yielding nothing when it holds no assistant usage.
 */
protocol SubagentTranscriptSummarizing {
    func summarize(file: URL) -> SubagentTranscriptSummary?
}

/**
 solid-name: SubagentTranscriptSummarizer
 solid-category: service
 solid-description: Scans a subagent transcript with usage, edit, tool and title trackers and prices it. The model with the most messages
   is reported as the dominant model.
 */
struct SubagentTranscriptSummarizer: SubagentTranscriptSummarizing {
    private let scanner: TranscriptScanning
    private let trackers: TranscriptTrackerFactory
    private let costSummarizer: UsageCostSummarizing
    private let modelResolver: ModelResolving
    private let modificationDates: FileModificationDateReading

    init(
        scanner: TranscriptScanning,
        trackers: TranscriptTrackerFactory,
        costSummarizer: UsageCostSummarizing,
        modelResolver: ModelResolving,
        modificationDates: FileModificationDateReading
    ) {
        self.scanner = scanner
        self.trackers = trackers
        self.costSummarizer = costSummarizer
        self.modelResolver = modelResolver
        self.modificationDates = modificationDates
    }

    func summarize(file: URL) -> SubagentTranscriptSummary? {
        let usageTracker = trackers.makeMessageUsageTracker(requiresModel: true)
        let editTracker = trackers.makeEditLineTracker()
        let toolTracker = trackers.makeToolCountTracker()
        let titleTracker = trackers.makeAITitleTracker()
        scanner.scan(at: file, observers: [usageTracker, editTracker, toolTracker, titleTracker])

        let summary = usageTracker.usageSummary
        guard !summary.records.isEmpty else {
            return nil
        }

        // Use the most common model and sum cost across all messages
        let costs = costSummarizer.summarize(summary.records)
        let lines = editTracker.lineTotals
        return SubagentTranscriptSummary(
            displayModel: modelResolver.resolve(modelID: costs.dominantModelID).displayName,
            cost: costs.totalCost,
            lastInputTokens: summary.lastInputTokens,
            linesAdded: lines.added,
            linesRemoved: lines.removed,
            toolCounts: toolTracker.toolCounts,
            aiTitle: titleTracker.aiTitle,
            lastModified: modificationDates.modificationDate(of: file)?.timeIntervalSince1970 ?? 0
        )
    }
}
