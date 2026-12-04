/**
 solid-name: ToolDataDecoding
 solid-category: abstraction
 solid-description: Contract for decoding the input of one tool into structured tool data.
 */
protocol ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData
}

/**
 solid-name: EditToolDecoder
 solid-category: service
 solid-description: Decodes the input of the Edit tool into edit tool data.
 */
struct EditToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .edit(EditToolData(
            filePath: input.string("file_path"),
            oldString: input.string("old_string"),
            newString: input.string("new_string"),
            replaceAll: input.flag("replace_all")
        ))
    }
}
