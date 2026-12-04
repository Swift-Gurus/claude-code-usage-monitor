/**
 solid-name: GrepToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Grep tool into grep tool data.
 */
struct GrepToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .grep(GrepToolData(pattern: input.string("pattern"), path: input.string("path")))
    }
}
