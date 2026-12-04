/**
 solid-name: ToolResponseResolution
 solid-category: model
 solid-description: Pairs a resolved tool prompt response with the optional text it contributes to the user message.
 */
struct ToolResponseResolution {
    let response: ToolResponse
    let text: String?
}
