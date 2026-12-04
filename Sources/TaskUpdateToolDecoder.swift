/**
 solid-name: TaskUpdateToolDecoder
 solid-category: service
 solid-description: Decodes the input of the TaskUpdate tool into task update data.
 */
struct TaskUpdateToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        .taskUpdate(TaskUpdateToolData(taskId: input.string("taskId"), status: input.string("status")))
    }
}
