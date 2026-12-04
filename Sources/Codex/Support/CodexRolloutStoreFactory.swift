import Foundation

/**
 solid-name: CodexRolloutStoreFactory
 solid-category: factory
 solid-description: Creates the rollout store of a Codex home by wiring the file locator, index reader, line appliers, parser and event reader.
 */
struct CodexRolloutStoreFactory {
    func makeStore(paths: CodexPaths) -> CodexRolloutStore {
        let decoder = CodexJSONLFileDecoder()
        let dateParser = CodexDateParser()
        let extractor = CodexRolloutThreadIDExtractor()
        let modificationDates = FileSystemModificationDateReader(fileSystem: FileManager.default)
        let locator = CodexRolloutFileLocator(
            paths: paths,
            fileManager: .default,
            threadIDExtractor: extractor,
            modificationDates: modificationDates
        )
        let parser = CodexRolloutParser(
            decoder: decoder,
            dateParser: dateParser,
            appliersByLineType: [
                "session_meta": CodexSessionMetaApplier(dateParser: dateParser),
                "turn_context": CodexTurnContextApplier(),
                "event_msg": CodexTokenCountApplier(rateLimitMapper: CodexRateLimitMapper())
            ],
            threadIDExtractor: extractor,
            modificationDates: modificationDates
        )
        return CodexRolloutStore(
            titleReader: CodexSessionIndexReader(paths: paths, decoder: decoder),
            locator: locator,
            eventReader: CodexRolloutEventReader(
                locator: locator,
                decoder: decoder,
                summarizer: CodexRolloutLineSummarizer(),
                dateParser: dateParser
            ),
            rolloutParser: CodexParsedRolloutReader(locator: locator, parser: parser, threadIDExtractor: extractor)
        )
    }
}
