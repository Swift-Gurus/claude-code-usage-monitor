import Foundation

/**
 solid-name: TranscriptTrackerFactory
 solid-category: factory
 solid-description: Creates fresh transcript trackers, wiring in the line counter and timestamp parser they depend on.
 */
struct TranscriptTrackerFactory {
    typealias MessageUsageObserver = JSONLEntryObserving & MessageUsageReporting
    typealias EditLineObserver = EditLineReporting & JSONLEntryObserving
    typealias ToolCountObserver = JSONLEntryObserving & ToolCountReporting
    typealias TimestampRangeObserver = JSONLEntryObserving & TimestampRangeReporting
    typealias AITitleObserver = AITitleReporting & JSONLEntryObserving

    private let lineCounter: TextLineCounting
    private let timestampParser: TimestampParsing

    init(lineCounter: TextLineCounting, timestampParser: TimestampParsing) {
        self.lineCounter = lineCounter
        self.timestampParser = timestampParser
    }

    func makeMessageUsageTracker(requiresModel: Bool) -> MessageUsageObserver {
        MessageUsageTracker(requiresModel: requiresModel)
    }

    func makeEditLineTracker() -> EditLineObserver {
        EditLineTracker(lineCounter: lineCounter)
    }

    func makeToolCountTracker() -> ToolCountObserver {
        ToolCountTracker()
    }

    func makeTimestampRangeTracker() -> TimestampRangeObserver {
        TimestampRangeTracker(timestampParser: timestampParser)
    }

    func makeAITitleTracker() -> AITitleObserver {
        AITitleTracker()
    }
}
