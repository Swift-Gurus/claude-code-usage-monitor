import Foundation

/**
 solid-name: AssistantLineHandling
 solid-category: abstraction
 solid-description: Contract for adding the assistant message of a transcript line to the conversation.
 */
protocol AssistantLineHandling {
    var promptToolIDs: Set<String> { get }

    mutating func handle(
        message: [String: Any],
        contentArr: [[String: Any]],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: inout ToolUseIndexing
    )
}

/**
 solid-name: AssistantLineHandler
 solid-category: service
 solid-description: Parses the assistant message of a transcript line and merges it into the conversation, deduplicating streamed partials.
 */
struct AssistantLineHandler: AssistantLineHandling {
    private var assistantMessageParser: AssistantMessageParsing
    private var messageBuilder: MessageBuilding

    var promptToolIDs: Set<String> {
        assistantMessageParser.promptToolIDs
    }

    init(assistantMessageParser: AssistantMessageParsing, messageBuilder: MessageBuilding) {
        self.assistantMessageParser = assistantMessageParser
        self.messageBuilder = messageBuilder
    }

    mutating func handle(
        message: [String: Any],
        contentArr: [[String: Any]],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: inout ToolUseIndexing
    ) {
        let parsed = assistantMessageParser.parse(
            model: message["model"] as? String,
            contentArr: contentArr,
            timestamp: timestamp,
            rawUsage: JSONObject(fields: message).object(forKey: "usage"),
            messageID: message["id"] as? String ?? "assistant-\(result.count)"
        )
        if let parsed {
            messageBuilder.addAssistantMessage(parsed, into: &result, assistantIdxByToolUseID: &assistantIdxByToolUseID)
        }
    }
}
