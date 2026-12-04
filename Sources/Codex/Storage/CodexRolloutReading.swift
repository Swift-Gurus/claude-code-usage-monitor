import Foundation

/**
 solid-name: CodexSessionTitleReading
 solid-category: abstraction
 solid-description: Contract for reading the indexed titles of Codex sessions.
 */
protocol CodexSessionTitleReading {
    func indexedSessionTitles() -> [String: String]
}

/**
 solid-name: CodexRolloutLocating
 solid-category: abstraction
 solid-description: Contract for locating rollout files by modification date or by thread.
 */
protocol CodexRolloutLocating {
    func rolloutURLs(modifiedSince date: Date) -> [URL]
    func rolloutURL(threadID: String) -> URL?
}

/**
 solid-name: CodexRolloutEventReading
 solid-category: abstraction
 solid-description: Contract for reading the summarized events of a thread rollout.
 */
protocol CodexRolloutEventReading {
    func rolloutEvents(threadID: String, limit: Int) -> [CodexRolloutEvent]
}

/**
 solid-name: CodexRolloutParsing
 solid-category: abstraction
 solid-description: Contract for parsing thread rollouts into session metadata.
 */
protocol CodexRolloutParsing {
    func parsedRollout(threadID: String, fallbackTitle: String) -> CodexParsedRollout?
    func recentParsedRollouts(now: Date, threshold: TimeInterval, titlesByID: [String: String]) -> [String: CodexParsedRollout]
}

/// Everything a consumer can read from Codex rollouts, composed from the focused contracts above.
typealias CodexRolloutReading = CodexRolloutEventReading & CodexRolloutLocating & CodexRolloutParsing & CodexSessionTitleReading
