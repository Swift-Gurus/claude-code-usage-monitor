/**
 solid-name: UserMessageBuilderFactory
 solid-category: factory
 solid-description: Creates the user message builder by registering one content applier per user content item type.
 */
struct UserMessageBuilderFactory {
    func makeBuilder() -> UserMessageBuilder {
        UserMessageBuilder(appliersByItemType: [
            "text": UserTextItemApplier(),
            "tool_result": UserToolResultItemApplier(
                contentReader: ToolResultContentReader(),
                responseResolver: ToolResponseResolver()
            )
        ])
    }
}
