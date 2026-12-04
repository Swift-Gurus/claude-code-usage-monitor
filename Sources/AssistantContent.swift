/**
 solid-name: AssistantContent
 solid-category: model
 solid-description: Holds the texts, thinking parts and tool calls read from the content items of an assistant message.
 */
struct AssistantContent {
    let texts: [String]
    let thinkingParts: [String]
    let tools: [LogToolCall]

    var isDisplayable: Bool {
        !texts.isEmpty || !tools.isEmpty || !thinkingParts.isEmpty
    }
}
