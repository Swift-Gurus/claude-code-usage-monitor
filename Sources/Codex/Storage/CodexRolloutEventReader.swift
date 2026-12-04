import Foundation

/**
 solid-name: CodexRolloutEventReader
 solid-category: service
 solid-description: Reads the lines of a thread rollout as summarized events, newest first and limited in count.
 */
struct CodexRolloutEventReader: CodexRolloutEventReading {
    private let locator: CodexRolloutLocating
    private let decoder: CodexJSONLDecoding
    private let summarizer: CodexRolloutLineSummarizing
    private let dateParser: CodexDateParsing

    init(
        locator: CodexRolloutLocating,
        decoder: CodexJSONLDecoding,
        summarizer: CodexRolloutLineSummarizing,
        dateParser: CodexDateParsing
    ) {
        self.locator = locator
        self.decoder = decoder
        self.summarizer = summarizer
        self.dateParser = dateParser
    }

    func rolloutEvents(threadID: String, limit: Int) -> [CodexRolloutEvent] {
        guard let url = locator.rolloutURL(threadID: threadID) else {
            return []
        }
        let events = decoder.decodeLines(at: url, as: CodexRolloutLine.self).map(event)
        return Array(events.suffix(limit)).reversed()
    }

    private func event(from line: CodexRolloutLine) -> CodexRolloutEvent {
        let summary = summarizer.summary(of: line)
        return CodexRolloutEvent(
            id: UUID().uuidString,
            timestamp: line.timestamp.flatMap(dateParser.parse),
            kind: summary.kind,
            summary: summary.text
        )
    }
}
