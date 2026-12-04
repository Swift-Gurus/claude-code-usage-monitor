/**
 solid-name: GlobToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Glob tool into glob tool data.
 */
struct GlobToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .glob(GlobToolData(pattern: input.string("pattern"), path: input.string("path")))
    }
}
