/**
 solid-name: UserMessageContext
 solid-category: model
 solid-description: Carries the line level tool result and the identifiers of prompting tools that influence how user content items are read.
 */
struct UserMessageContext {
    let toolUseResult: Any?
    let promptToolIDs: Set<String>
}
