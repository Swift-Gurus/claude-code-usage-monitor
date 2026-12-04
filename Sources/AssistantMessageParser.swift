import Foundation

/**
 solid-name: AssistantMessageParsing
 solid-category: abstraction
 solid-description: Contract for parsing assistant messages and identifying tool calls that require user responses.
 */
protocol AssistantMessageParsing {
    var promptToolIDs: Set<String> { get }

    mutating func parse(
        model: String?,
        contentArr: [[String: Any]],
        timestamp: Date?,
        rawUsage: JSONObject?,
        messageID: String
    ) -> LogMessage?
}

/**
 solid-name: AssistantMessageParser
 solid-category: service
 solid-description: Parses assistant message content, extracts token usage information, and identifies tool calls that require user responses.
 */
struct AssistantMessageParser: AssistantMessageParsing {
    private let contentReader: AssistantContentReading
    private let usageParser: TokenUsageParsing
    private(set) var promptToolIDs: Set<String> = []

    init(contentReader: AssistantContentReading, usageParser: TokenUsageParsing) {
        self.contentReader = contentReader
        self.usageParser = usageParser
    }

    mutating func parse(
        model: String?,
        contentArr: [[String: Any]],
        timestamp: Date?,
        rawUsage: JSONObject?,
        messageID: String
    ) -> LogMessage? {
        let content = contentReader.read(contentArr)
        promptToolIDs.formUnion(content.tools.filter(\.data.needsPrompt).map(\.id))

        guard content.isDisplayable else {
            return nil
        }
        var logMsg = LogMessage(
            id: messageID,
            role: .assistant,
            model: model,
            timestamp: timestamp,
            thinking: content.thinkingParts.isEmpty ? nil : content.thinkingParts.joined(separator: "\n\n"),
            textContent: content.texts,
            toolCalls: content.tools,
            toolResultIDs: [],
            toolResponses: [:],
            toolResultContents: [:]
        )
        logMsg.usage = rawUsage.map { usageParser.usage(from: $0.fields) }
        return logMsg
    }
}
