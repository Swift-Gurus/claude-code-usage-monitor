import Foundation

/**
 solid-name: LogParser
 solid-category: utility
 solid-description: Parses a JSONL conversation file into display-ready log messages, deduplicating assistant messages by ID.
 */
struct LogParser: LogMessageParsing {
    private let lineReader: JSONLRawLineReading
    private let timestampParser: TimestampParsing
    private let hookLineHandler: HookLineHandling
    private let conversationLineHandler: ConversationLineHandling

    init(
        lineReader: JSONLRawLineReading,
        timestampParser: TimestampParsing,
        hookLineHandler: HookLineHandling,
        conversationLineHandler: ConversationLineHandling
    ) {
        self.lineReader = lineReader
        self.timestampParser = timestampParser
        self.hookLineHandler = hookLineHandler
        self.conversationLineHandler = conversationLineHandler
    }

    /// Parse a JSONL file into display-ready messages.
    /// Deduplicates assistant messages by message.id (last entry wins).
    /// User messages are kept in order.
    func parseMessages(at url: URL) -> [LogMessage] {
        var result: [LogMessage] = []
        var assistantIdxByToolUseID: ToolUseIndexing = ToolUseIndex()
        var hookLineHandler = hookLineHandler
        var conversationLineHandler = conversationLineHandler

        for raw in lineReader.readLines(at: url) {
            let type = raw["type"] as? String ?? ""
            let timestamp = (raw["timestamp"] as? String).flatMap(timestampParser.date)

            if hookLineHandler.handle(
                type: type,
                raw: raw,
                timestamp: timestamp,
                result: &result,
                assistantIdxByToolUseID: assistantIdxByToolUseID
            ) {
                continue
            }
            conversationLineHandler.handle(
                type: type,
                raw: raw,
                timestamp: timestamp,
                result: &result,
                assistantIdxByToolUseID: &assistantIdxByToolUseID
            )
        }

        return result
    }
}
