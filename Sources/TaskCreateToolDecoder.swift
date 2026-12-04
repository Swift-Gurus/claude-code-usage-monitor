/**
 solid-name: TaskCreateToolDecoder
 solid-category: service
 solid-description: Decodes the input of the TaskCreate tool into task creation data.
 */
struct TaskCreateToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .taskCreate(TaskCreateToolData(
            subject: input.string("subject"),
            description: input.string("description"),
            activeForm: input.string("activeForm")
        ))
    }
}
