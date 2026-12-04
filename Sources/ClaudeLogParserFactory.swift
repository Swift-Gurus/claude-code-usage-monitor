import Foundation

/**
 solid-name: ClaudeLogParserFactory
 solid-category: factory
 solid-description: Creates the Claude log parser by composing the line reader, timestamp parser, hook handler and conversation handler.
 */
struct ClaudeLogParserFactory {
    func makeParser() -> LogParser {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return LogParser(
            lineReader: JSONLRawLineReader(),
            timestampParser: ISO8601TimestampParser(formatter: formatter),
            hookLineHandler: HookLineHandlerFactory().makeHandler(),
            conversationLineHandler: makeConversationLineHandler()
        )
    }

    func makeConversationLineHandler() -> ConversationLineHandler {
        ConversationLineHandler(
            userMessageBuilder: UserMessageBuilderFactory().makeBuilder(),
            messageFactory: DefaultMessageFactory(),
            assistantLineHandler: makeAssistantLineHandler()
        )
    }

    func makeAssistantLineHandler() -> AssistantLineHandler {
        let toolCallReader = AssistantToolCallReader(toolDataParser: ToolDataParserFactory().makeParser())
        return AssistantLineHandler(
            assistantMessageParser: AssistantMessageParser(
                contentReader: AssistantContentReader(toolCallReader: toolCallReader),
                usageParser: TokenUsageParser()
            ),
            messageBuilder: MessageBuilder()
        )
    }
}
