/**
 solid-name: LogDerivedStateBuilder
 solid-category: utility
 solid-description: Derives displayed messages, reconstructed tasks, tool results, pending prompt and session stats from log messages.
 */
struct LogDerivedStateBuilder: LogDerivedStateBuilding {
    func buildState(from messages: [LogMessage]) -> LogDerivedState {
        // 8. debuidling the deribed state
        let reconstruction = TaskListReconstruction(messages: messages)
        return LogDerivedState(
            displayedMessages: messages.filter { !$0.textContent.isEmpty || !$0.toolCalls.isEmpty || $0.thinking != nil },
            taskList: reconstruction.tasks,
            completedTaskCount: reconstruction.tasks.filter { $0.status == "completed" }.count,
            toolResultLookup: reconstruction.toolResultLookup,
            pendingPrompt: reconstruction.pendingPrompt,
            sessionStats: SessionStatsAggregatorFactory().makeAggregator(messages: messages).aggregate()
        )
    }
}
