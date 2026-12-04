import Foundation

/**
 solid-name: CodexRolloutStore
 solid-category: service
 solid-description: Presents titles, rollout locations, rollout events and parsed rollouts of a Codex home through one entry point by
   delegating to focused readers.
 */
struct CodexRolloutStore: CodexRolloutReading {
    private let titleReader: CodexSessionTitleReading
    private let locator: CodexRolloutLocating
    private let eventReader: CodexRolloutEventReading
    private let rolloutParser: CodexRolloutParsing

    init(
        titleReader: CodexSessionTitleReading,
        locator: CodexRolloutLocating,
        eventReader: CodexRolloutEventReading,
        rolloutParser: CodexRolloutParsing
    ) {
        self.titleReader = titleReader
        self.locator = locator
        self.eventReader = eventReader
        self.rolloutParser = rolloutParser
    }

    func indexedSessionTitles() -> [String: String] {
        titleReader.indexedSessionTitles()
    }

    func rolloutURLs(modifiedSince date: Date) -> [URL] {
        locator.rolloutURLs(modifiedSince: date)
    }

    func rolloutURL(threadID: String) -> URL? {
        locator.rolloutURL(threadID: threadID)
    }

    func rolloutEvents(threadID: String, limit: Int) -> [CodexRolloutEvent] {
        eventReader.rolloutEvents(threadID: threadID, limit: limit)
    }

    func parsedRollout(threadID: String, fallbackTitle: String) -> CodexParsedRollout? {
        rolloutParser.parsedRollout(threadID: threadID, fallbackTitle: fallbackTitle)
    }

    func recentParsedRollouts(now: Date, threshold: TimeInterval, titlesByID: [String: String]) -> [String: CodexParsedRollout] {
        rolloutParser.recentParsedRollouts(now: now, threshold: threshold, titlesByID: titlesByID)
    }
}
