/**
 solid-name: WriteToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Write tool into write tool data.
 */
struct WriteToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .write(WriteToolData(filePath: input.string("file_path"), content: input.string("content")))
    }
}
