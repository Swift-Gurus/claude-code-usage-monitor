import Foundation

/**
 solid-name: AssistantToolCallReading
 solid-category: abstraction
 solid-description: Contract for reading a tool use content item into a tool call.
 */
protocol AssistantToolCallReading {
    func toolCall(from item: [String: Any]) -> LogToolCall?
}

/**
 solid-name: AssistantToolCallReader
 solid-category: service
 solid-description: Reads a tool use content item into a tool call whose data comes from the tool data parser, skipping items without name or input.
 */
struct AssistantToolCallReader: AssistantToolCallReading {
    private let toolDataParser: ToolDataParsing

    init(toolDataParser: ToolDataParsing) {
        self.toolDataParser = toolDataParser
    }

    func toolCall(from item: [String: Any]) -> LogToolCall? {
        guard let name = item["name"] as? String, let input = item["input"] as? [String: Any] else {
            return nil
        }
        let toolID = item["id"] as? String ?? UUID().uuidString
        return LogToolCall(id: toolID, name: name, data: toolDataParser.parseToolData(name: name, input: input))
    }
}
