import Foundation

/**
 solid-name: ConversationLineHandling
 solid-category: abstraction
 solid-description: Contract for turning one user or assistant transcript line into messages of the conversation.
 */
protocol ConversationLineHandling {
    mutating func handle(
        type: String,
        raw: [String: Any],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: inout ToolUseIndexing
    )
}

/**
 solid-name: ConversationLineHandler
 solid-category: service
 solid-description: Turns user and assistant transcript lines into messages, reading plain user text, structured user content and assistant content.
 */
struct ConversationLineHandler: ConversationLineHandling {
    private let userMessageBuilder: UserMessageBuilding
    private let messageFactory: MessageFactory
    private var assistantLineHandler: AssistantLineHandling

    init(
        userMessageBuilder: UserMessageBuilding,
        messageFactory: MessageFactory,
        assistantLineHandler: AssistantLineHandling
    ) {
        self.userMessageBuilder = userMessageBuilder
        self.messageFactory = messageFactory
        self.assistantLineHandler = assistantLineHandler
    }

    mutating func handle(
        type: String,
        raw: [String: Any],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: inout ToolUseIndexing
    ) {
        let message = raw["message"] as? [String: Any] ?? [:]
        guard let contentArr = message["content"] as? [[String: Any]] else {
            // User text messages without content array
            appendPlainUserText(type: type, message: message, timestamp: timestamp, result: &result)
            return
        }

        if type == "user" {
            let userMessage = userMessageBuilder.build(
                contentArr: contentArr,
                toolUseResult: raw["toolUseResult"],
                timestamp: timestamp,
                messageIndex: result.count,
                promptToolIDs: assistantLineHandler.promptToolIDs
            )
            result.append(contentsOf: userMessage.map { [$0] } ?? [])
        } else if type == "assistant" {
            assistantLineHandler.handle(
                message: message,
                contentArr: contentArr,
                timestamp: timestamp,
                result: &result,
                assistantIdxByToolUseID: &assistantIdxByToolUseID
            )
        }
    }

    private func appendPlainUserText(type: String, message: [String: Any], timestamp: Date?, result: inout [LogMessage]) {
        guard type == "user", let text = message["content"] as? String, !text.isEmpty else {
            return
        }
        result.append(messageFactory.makeUserTextMessage(id: "user-\(result.count)", timestamp: timestamp, text: text))
    }
}
