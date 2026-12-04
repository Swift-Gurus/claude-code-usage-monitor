/**
 solid-name: WebSearchToolDecoder
 solid-category: service
 solid-description: Decodes the input of the WebSearch tool into web search data.
 */
struct WebSearchToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .webSearch(WebSearchToolData(query: input.string("query")))
    }
}
