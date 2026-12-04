import Foundation

/**
 solid-name: TaskListReconstruction
 solid-category: model
 solid-description: Reconstructs task and interaction state from message history.
 */
struct TaskListReconstruction {
    let tasks: [TaskListItem]
    let toolResultLookup: [String: String]
    let pendingPrompt: LogToolCall?

    init(messages: [LogMessage]) {
        var items: [TaskListItem] = []
        var nextId = 1
        var lookup: [String: String] = [:]
        var resolvedIDs: Set<String> = []

        for msg in messages {
            resolvedIDs.formUnion(msg.toolResultIDs)
            for (tid, content) in msg.toolResultContents {
                lookup[tid] = content
            }
            for tc in msg.toolCalls {
                switch tc.data {
                case let .todoWrite(d):
                    items = d.todos.enumerated().map { idx, item in
                        TaskListItem(id: "todo-\(idx)", content: item.content, status: item.status, activeForm: "")
                    }

                case let .taskCreate(d):
                    let id = "\(nextId)"
                    nextId += 1
                    items.append(TaskListItem(id: id, content: d.subject, status: "pending", activeForm: d.activeForm))

                case let .taskUpdate(d):
                    if let idx = items.firstIndex(where: { $0.id == d.taskId }), !d.status.isEmpty {
                        items[idx].status = d.status
                    }

                default:
                    break
                }
            }
        }

        var prompt: LogToolCall?
        for msg in messages.reversed() where msg.role == .assistant {
            if let unresolved = msg.toolCalls.reversed().first(where: { !resolvedIDs.contains($0.id) && $0.data.needsPrompt }) {
                prompt = unresolved
                break
            }
        }

        tasks = items
        toolResultLookup = lookup
        pendingPrompt = prompt
    }
}
