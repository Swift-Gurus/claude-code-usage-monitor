/**
 solid-name: UserContentItemApplying
 solid-category: abstraction
 solid-description: Contract for folding one kind of user content item into the accumulated message content.
 */
protocol UserContentItemApplying {
    func apply(item: [String: Any], context: UserMessageContext, to content: inout UserMessageContent)
}

/**
 solid-name: UserTextItemApplier
 solid-category: service
 solid-description: Adds the text of a user text item to the message content when the text is not empty.
 */
struct UserTextItemApplier: UserContentItemApplying {
    func apply(item: [String: Any], context _: UserMessageContext, to content: inout UserMessageContent) {
        if let text = item["text"] as? String, !text.isEmpty {
            content.texts.append(text)
        }
    }
}
