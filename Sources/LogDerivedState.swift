/**
 solid-name: LogDerivedState
 solid-category: model
 solid-description: Holds the displayed messages, task list, tool results, pending prompt and stats derived from parsed log messages.
 */
struct LogDerivedState {
    var displayedMessages: [LogMessage] = []
    var taskList: [TaskListItem] = []
    var completedTaskCount = 0
    var toolResultLookup: [String: String] = [:]
    var pendingPrompt: LogToolCall?
    var sessionStats = SessionStats()
}
