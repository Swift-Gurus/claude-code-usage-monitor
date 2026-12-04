/**
 solid-name: CodexEventParserFactory
 solid-category: factory
 solid-description: Creates the Codex event parser with its event handlers and token usage configuration.
 */
struct CodexEventParserFactory {
    func makeEventParser(
        includeTokenUsageMessages: Bool,
        contentNormalizer: CodexEventContentNormalizing,
        resultAttacher: CodexToolResultAttaching
    ) -> CodexEventParser {
        let textNormalizer = WhitespaceTextNormalizer()
        return CodexEventParser(
            userHandler: CodexUserEventHandler(
                contentNormalizer: contentNormalizer,
                duplicateChecker: CodexUserMessageDuplicateChecker(textNormalizer: textNormalizer)
            ),
            reasoningHandler: CodexReasoningEventHandler(
                textNormalizer: textNormalizer,
                duplicateChecker: CodexReasoningDuplicateCheckerFactory().makeChecker(textNormalizer: textNormalizer)
            ),
            errorHandler: CodexErrorEventHandler(contentNormalizer: contentNormalizer),
            tokenHandler: makeTokenHandler(includeTokenUsageMessages: includeTokenUsageMessages),
            mcpCompletionHandler: CodexMCPCompletionEventHandler(messageBuilder: makeMCPCompletionMessageBuilder()),
            resultHandler: CodexResultEventHandler(
                contentNormalizer: contentNormalizer,
                resultAttacher: resultAttacher
            ),
            genericHandler: CodexGenericEventHandler(contentNormalizer: contentNormalizer)
        )
    }

    private func makeTokenHandler(includeTokenUsageMessages: Bool) -> CodexEventHandling {
        CodexTokenEventHandler(
            messageBuilder: CodexTokenUsageMessageBuilder(
                usageCalculator: CodexTokenUsageCalculator(),
                presenceChecker: TokenUsagePresenceChecker(),
                includesMessages: includeTokenUsageMessages
            )
        )
    }

    private func makeMCPCompletionMessageBuilder() -> CodexMCPCompletionMessageBuilding {
        CodexMCPCompletionMessageBuilder(
            toolNameResolver: CodexMCPToolNameResolver(),
            valueConverter: JSONValueDictionaryConverter(),
            toolDataParser: ToolDataParserFactory().makeParser(),
            resultFormatter: CodexMCPResultFormatter(
                successFormatter: CodexMCPSuccessFormatter(textNormalizer: WhitespaceTextNormalizer()),
                failureFormatter: CodexMCPFailureFormatter(jsonRenderer: JSONValueTextRenderer()),
                durationFormatter: CodexEventDurationFormatter()
            )
        )
    }
}
