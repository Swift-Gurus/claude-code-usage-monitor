import Foundation

/**
 solid-name: CodexParsedRolloutReader
 solid-category: service
 solid-description: Parses the rollout of one thread or of every recently modified rollout, keyed by thread identifier.
 */
struct CodexParsedRolloutReader: CodexRolloutParsing {
    private let locator: CodexRolloutLocating
    private let parser: CodexRolloutFileParsing
    private let threadIDExtractor: CodexRolloutThreadIDExtracting

    init(
        locator: CodexRolloutLocating,
        parser: CodexRolloutFileParsing,
        threadIDExtractor: CodexRolloutThreadIDExtracting
    ) {
        self.locator = locator
        self.parser = parser
        self.threadIDExtractor = threadIDExtractor
    }

    func parsedRollout(threadID: String, fallbackTitle: String) -> CodexParsedRollout? {
        guard let url = locator.rolloutURL(threadID: threadID) else {
            return nil
        }
        return parser.parse(at: url, fallbackTitle: fallbackTitle)
    }

    func recentParsedRollouts(now: Date, threshold: TimeInterval, titlesByID: [String: String]) -> [String: CodexParsedRollout] {
        var rollouts: [String: CodexParsedRollout] = [:]
        for url in locator.rolloutURLs(modifiedSince: now.addingTimeInterval(-threshold)) {
            let threadID = threadIDExtractor.threadID(from: url)
            if let parsed = parser.parse(at: url, fallbackTitle: titlesByID[threadID] ?? "") {
                rollouts[threadID] = parsed
            }
        }
        return rollouts
    }
}
