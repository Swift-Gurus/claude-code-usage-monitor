/**
 solid-name: AssistantContentReading
 solid-category: abstraction
 solid-description: Contract for reading the content items of an assistant message.
 */
protocol AssistantContentReading {
    func read(_ contentArr: [[String: Any]]) -> AssistantContent
}

/**
 solid-name: AssistantContentReader
 solid-category: service
 solid-description: Reads non empty texts, non empty thinking parts and tool calls from assistant content items, in order.
 */
struct AssistantContentReader: AssistantContentReading {
    private let toolCallReader: AssistantToolCallReading

    init(toolCallReader: AssistantToolCallReading) {
        self.toolCallReader = toolCallReader
    }

    func read(_ contentArr: [[String: Any]]) -> AssistantContent {
        var texts: [String] = []
        var thinkingParts: [String] = []
        var tools: [LogToolCall] = []

        for item in contentArr {
            switch item["type"] as? String ?? "" {
            case "text":
                texts.append(contentsOf: nonEmptyText(in: item, key: "text"))

            case "thinking":
                thinkingParts.append(contentsOf: nonEmptyText(in: item, key: "thinking"))

            case "tool_use":
                tools.append(contentsOf: toolCallReader.toolCall(from: item).map { [$0] } ?? [])

            default:
                break
            }
        }
        return AssistantContent(texts: texts, thinkingParts: thinkingParts, tools: tools)
    }

    private func nonEmptyText(in item: [String: Any], key: String) -> [String] {
        guard let text = item[key] as? String, !text.isEmpty else {
            return []
        }
        return [text]
    }
}
