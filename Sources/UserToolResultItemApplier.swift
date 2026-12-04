/**
 solid-name: UserToolResultItemApplier
 solid-category: service
 solid-description: Registers a tool result item, keeps its text and records how the user responded to the tool prompt.
 */
struct UserToolResultItemApplier: UserContentItemApplying {
    private let contentReader: ToolResultContentReading
    private let responseResolver: ToolResponseResolving

    init(contentReader: ToolResultContentReading, responseResolver: ToolResponseResolving) {
        self.contentReader = contentReader
        self.responseResolver = responseResolver
    }

    func apply(item: [String: Any], context: UserMessageContext, to content: inout UserMessageContent) {
        guard let toolID = item["tool_use_id"] as? String else {
            return
        }
        content.resultIDs.insert(toolID)
        if let text = contentReader.content(from: item) {
            content.resultContents[toolID] = text
        }
        let resolution = responseResolver.resolve(
            isError: item["is_error"] as? Bool ?? false,
            toolUseResult: context.toolUseResult,
            isPrompted: context.promptToolIDs.contains(toolID)
        )
        if let resolution {
            content.responses[toolID] = resolution.response
            content.texts.append(contentsOf: resolution.text.map { [$0] } ?? [])
        }
    }
}
