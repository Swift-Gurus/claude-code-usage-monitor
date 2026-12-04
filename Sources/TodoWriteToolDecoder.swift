/**
 solid-name: TodoWriteToolDecoder
 solid-category: service
 solid-description: Decodes the input of the TodoWrite tool into todo items whose status defaults to pending.
 */
struct TodoWriteToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        let items = input.dictionaries("todos").map { todo in
            TodoItem(content: todo["content"] as? String ?? "", status: todo["status"] as? String ?? "pending")
        }
        return .todoWrite(TodoWriteToolData(todos: items))
    }
}
