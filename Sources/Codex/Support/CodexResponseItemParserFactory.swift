import Foundation

/**
 solid-name: CodexResponseItemParserFactory
 solid-category: factory
 solid-description: Creates the Codex response item parser with its message, reasoning, invocation and output handlers.
 */
struct CodexResponseItemParserFactory {
    func makeResponseItemParser(
        contentNormalizer: CodexEventContentNormalizing,
        resultAttacher: CodexToolResultAttaching
    ) -> CodexResponseItemParser {
        let textNormalizer = WhitespaceTextNormalizer()
        let jsonDecoder = makeJSONDecoder()
        return CodexResponseItemParser(
            messageHandler: CodexResponseMessageHandler(roleResolver: CodexMessageRoleResolver()),
            reasoningHandler: CodexReasoningResponseHandler(
                textNormalizer: textNormalizer,
                duplicateChecker: CodexReasoningDuplicateCheckerFactory().makeChecker(textNormalizer: textNormalizer)
            ),
            invocationHandler: CodexToolInvocationHandler(
                inputResolver: CodexToolInputResolver(
                    jsonDecoder: jsonDecoder,
                    contentNormalizer: contentNormalizer
                ),
                messageRecorder: makeMessageRecorder()
            ),
            outputHandler: CodexToolOutputHandler(
                jsonDecoder: jsonDecoder,
                textContentResolver: CodexTextContentResolver(),
                contentNormalizer: contentNormalizer,
                resultAttacher: resultAttacher
            )
        )
    }

    private func makeJSONDecoder() -> JSONDictionaryDecoding {
        JSONDictionaryDecoder(dataDecoder: JSONDecoder(), valueConverter: JSONValueDictionaryConverter())
    }

    private func makeMessageRecorder() -> CodexToolCallMessageRecording {
        CodexToolCallMessageRecorder(
            toolCallParser: CodexToolCallParser(
                toolDataParser: ToolDataParserFactory().makeParser(),
                mcpToolNameExtractor: MCPToolNameExtractor()
            ),
            callCanonicalizer: CodexToolCallCanonicalizer()
        )
    }
}
