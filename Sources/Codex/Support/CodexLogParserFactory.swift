/**
 solid-name: CodexLogParserFactory
 solid-category: factory
 solid-description: Creates the Codex log parser by composing the rollout reader, parsers and state builder.
 */
struct CodexLogParserFactory {
    func makeParser(includeTokenUsageMessages: Bool) -> CodexLogParser {
        let normalizerFactory = CodexContentNormalizerFactory()
        let contentNormalizer = normalizerFactory.makeContentNormalizer()
        let resultAttacher = normalizerFactory.makeResultAttacher()
        return CodexLogParser(
            rolloutReader: CodexRolloutReader(
                lineDecoder: CodexJSONLFileDecoder(),
                dateParser: CodexDateParser()
            ),
            responseItemParser: CodexResponseItemParserFactory().makeResponseItemParser(
                contentNormalizer: contentNormalizer,
                resultAttacher: resultAttacher
            ),
            eventParser: CodexEventParserFactory().makeEventParser(
                includeTokenUsageMessages: includeTokenUsageMessages,
                contentNormalizer: contentNormalizer,
                resultAttacher: resultAttacher
            ),
            stateBuilder: CodexLogParseStateBuilder(
                completionTrackerBuilder: CodexMCPCompletionTrackerBuilder(
                    toolNameResolver: CodexMCPToolNameResolver()
                )
            )
        )
    }
}
