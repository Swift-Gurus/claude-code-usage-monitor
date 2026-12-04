@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexRolloutStoreStub
 solid-category: test-double
 solid-description: Supplies fixed Codex rollout files to resolver tests.
 */
struct CodexRolloutStoreStub: CodexRolloutReading {
    let urls: [URL]

    func indexedSessionTitles() -> [String: String] {
        [:]
    }

    func rolloutURLs(modifiedSince _: Date) -> [URL] {
        urls
    }

    func rolloutURL(threadID _: String) -> URL? {
        nil
    }

    func rolloutEvents(threadID _: String, limit _: Int) -> [CodexRolloutEvent] {
        []
    }

    func parsedRollout(threadID _: String, fallbackTitle _: String) -> CodexParsedRollout? {
        nil
    }

    func recentParsedRollouts(
        now _: Date,
        threshold _: TimeInterval,
        titlesByID _: [String: String]
    ) -> [String: CodexParsedRollout] {
        [:]
    }
}
