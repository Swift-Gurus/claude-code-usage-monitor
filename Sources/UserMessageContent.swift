/**
 solid-name: UserMessageContent
 solid-category: model
 solid-description: Accumulates the texts, resolved tool result identifiers, prompt responses and result contents gathered from a user message.
 */
struct UserMessageContent {
    var texts: [String] = []
    var resultIDs: Set<String> = []
    var responses: [String: ToolResponse] = [:]
    var resultContents: [String: String] = [:]

    var isDisplayable: Bool {
        !texts.isEmpty || !resultIDs.isEmpty
    }
}
