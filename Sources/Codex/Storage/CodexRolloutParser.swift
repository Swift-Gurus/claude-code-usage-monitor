import Foundation

/**
 solid-name: CodexRolloutFileParsing
 solid-category: abstraction
 solid-description: Contract for parsing one rollout file into session metadata.
 */
protocol CodexRolloutFileParsing {
    func parse(at url: URL, fallbackTitle: String) -> CodexParsedRollout?
}

/**
 solid-name: CodexRolloutParser
 solid-category: service
 solid-description: Reads a rollout file line by line through the applier of each line kind and yields session metadata when a working
   directory is known.
 */
struct CodexRolloutParser: CodexRolloutFileParsing {
    private let decoder: CodexJSONLDecoding
    private let dateParser: CodexDateParsing
    private let appliersByLineType: [String: CodexRolloutLineApplying]
    private let threadIDExtractor: CodexRolloutThreadIDExtracting
    private let modificationDates: FileModificationDateReading

    init(
        decoder: CodexJSONLDecoding,
        dateParser: CodexDateParsing,
        appliersByLineType: [String: CodexRolloutLineApplying],
        threadIDExtractor: CodexRolloutThreadIDExtracting,
        modificationDates: FileModificationDateReading
    ) {
        self.decoder = decoder
        self.dateParser = dateParser
        self.appliersByLineType = appliersByLineType
        self.threadIDExtractor = threadIDExtractor
        self.modificationDates = modificationDates
    }

    func parse(at url: URL, fallbackTitle: String) -> CodexParsedRollout? {
        var draft = CodexRolloutDraft(title: fallbackTitle)
        for line in decoder.decodeLines(at: url, as: CodexRolloutLine.self) {
            if let timestamp = line.timestamp.flatMap(dateParser.parse) {
                draft.updatedAt = max(draft.updatedAt, timestamp)
            }
            if let payload = line.payload {
                appliersByLineType[line.type]?.apply(payload, to: &draft)
            }
        }

        guard !draft.cwd.isEmpty else {
            return nil
        }
        let updatedAt = draft.updatedAt == .distantPast
            ? modificationDates.modificationDate(of: url) ?? .distantPast
            : draft.updatedAt
        return CodexParsedRollout(
            threadID: threadIDExtractor.threadID(from: url),
            title: draft.title,
            cwd: draft.cwd,
            model: draft.model,
            updatedAt: updatedAt,
            startedAt: draft.startedAt == .distantPast ? updatedAt : draft.startedAt,
            totalTokens: draft.totalTokens,
            currentContextTokens: draft.currentContextTokens,
            contextWindow: draft.contextWindow,
            rateLimits: draft.rateLimits
        )
    }
}
