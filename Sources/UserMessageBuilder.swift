import Foundation

/**
 solid-name: UserMessageBuilding
 solid-category: abstraction
 solid-description: Contract for building LogMessage from user message content including tool interaction data.
 */
protocol UserMessageBuilding {
    func build(
        contentArr: [[String: Any]],
        toolUseResult: Any?,
        timestamp: Date?,
        messageIndex: Int,
        promptToolIDs: Set<String>
    ) -> LogMessage?
}

/**
 solid-name: UserMessageBuilder
 solid-category: service
 solid-description: Builds LogMessage from user message content including tool interaction data; returns nil when there's nothing displayable.
 */
struct UserMessageBuilder: UserMessageBuilding {
    private let appliersByItemType: [String: UserContentItemApplying]

    init(appliersByItemType: [String: UserContentItemApplying]) {
        self.appliersByItemType = appliersByItemType
    }

    func build(
        contentArr: [[String: Any]],
        toolUseResult: Any?,
        timestamp: Date?,
        messageIndex: Int,
        promptToolIDs: Set<String>
    ) -> LogMessage? {
        let context = UserMessageContext(toolUseResult: toolUseResult, promptToolIDs: promptToolIDs)
        var content = UserMessageContent()
        for item in contentArr {
            appliersByItemType[item["type"] as? String ?? ""]?.apply(item: item, context: context, to: &content)
        }

        guard content.isDisplayable else {
            return nil
        }
        return LogMessage(
            id: "user-\(messageIndex)",
            role: .user,
            model: nil,
            timestamp: timestamp,
            thinking: nil,
            textContent: content.texts,
            toolCalls: [],
            toolResultIDs: content.resultIDs,
            toolResponses: content.responses,
            toolResultContents: content.resultContents
        )
    }
}
