import Foundation

/**
 solid-name: TimestampRangeReporting
 solid-category: abstraction
 solid-description: Contract for reading the first and last timestamps observed in a transcript.
 */
protocol TimestampRangeReporting {
    var timestampRange: TimestampRange { get }
}

/**
 solid-name: TimestampRangeTracker
 solid-category: service
 solid-description: Tracks the first and last parseable entry timestamps of a transcript.
 */
final class TimestampRangeTracker: JSONLEntryObserving, TimestampRangeReporting {
    private let timestampParser: TimestampParsing
    private var first: Date?
    private var last: Date?

    var timestampRange: TimestampRange {
        TimestampRange(first: first, last: last)
    }

    init(timestampParser: TimestampParsing) {
        self.timestampParser = timestampParser
    }

    func observe(_ entry: JSONLEntry) {
        guard let raw = entry.timestamp, let date = timestampParser.date(from: raw) else {
            return
        }
        if first == nil {
            first = date
        }
        last = date
    }
}
