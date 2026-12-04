/**
 solid-name: WebFetchToolDecoder
 solid-category: service
 solid-description: Decodes the input of the WebFetch tool into web fetch data.
 */
struct WebFetchToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .webFetch(WebFetchToolData(url: input.string("url"), prompt: input.string("prompt")))
    }
}
