import Foundation

/// Builds `SessionStats` from parsed log messages. Tool calls are attributed by
/// scanning `toolCalls` directly; hook-synthesized chips are excluded and MCP calls
/// are split out from built-in tool counts. Token totals rely on `LogMessage.usage`
/// already being deduped by message id upstream (see `MessageBuilder`).
public struct SessionStatsAggregator {
    private let messages: [LogMessage]
    private let dayFormatter: DayFormatting
    private let recorder: SessionMessageStatsRecorder

    init(messages: [LogMessage], dayFormatter: DayFormatting, recorder: SessionMessageStatsRecorder) {
        self.messages = messages
        self.dayFormatter = dayFormatter
        self.recorder = recorder
    }

    /// Whole-file totals, used by the log-viewer inline panel. Delegates to
    /// `aggregateByDay` and folds every bucket together, since day partitioning
    /// doesn't change the additive totals.
    public func aggregate() -> SessionStats {
        aggregateByDay(fallbackDay: "").values.reduce(into: SessionStats()) { $0.merge($1) }
    }

    /// Buckets by the calendar day of each message's own timestamp. A message with no
    /// timestamp inherits the previous message's day; if none seen yet, falls back to
    /// `fallbackDay`. An MCP call whose tool_use and tool_result straddle a day
    /// boundary is attributed to the tool_use day, since that's the message being
    /// bucketed when the call is counted.
    public func aggregateByDay(fallbackDay: String) -> [String: SessionStats] {
        var byDay: [String: SessionStats] = [:]
        let resultContentByToolUseID = resultContentLookup()
        var currentDay = fallbackDay
        for message in messages {
            if let timestamp = message.timestamp {
                currentDay = dayFormatter.dayString(from: timestamp)
            }
            recorder.record(message, resultContentByToolUseID: resultContentByToolUseID, into: &byDay[currentDay, default: SessionStats()])
        }
        return byDay
    }

    /// A tool_result can land on a later JSONL line than its tool_use, so this is
    /// resolved once across all messages before walking them for counts.
    private func resultContentLookup() -> [String: String] {
        var lookup: [String: String] = [:]
        for message in messages {
            for (toolUseID, content) in message.toolResultContents {
                lookup[toolUseID] = content
            }
        }
        return lookup
    }
}
