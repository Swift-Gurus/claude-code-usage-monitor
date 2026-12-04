/**
 solid-name: ReadToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Read tool into read tool data with its optional offset and limit.
 */
struct ReadToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .read(ReadToolData(filePath: input.string("file_path"), offset: input.int("offset"), limit: input.int("limit")))
    }
}
