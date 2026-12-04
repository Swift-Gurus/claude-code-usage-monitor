import Foundation

/**
 solid-name: CodexLogParseStateBuilder
 solid-category: service
 solid-description: Creates fresh state for a Codex log parse.
 */
struct CodexLogParseStateBuilder: CodexLogParseStateBuilding {
    private let completionTrackerBuilder: CodexMCPCompletionTrackerBuilding

    init(completionTrackerBuilder: CodexMCPCompletionTrackerBuilding) {
        self.completionTrackerBuilder = completionTrackerBuilder
    }

    func makeState(rollouts: [CodexTimestampedRollout]) -> CodexLogParseState {
        CodexLogParseState(
            messages: CodexMessageStore(),
            toolCalls: CodexToolCallMessageIndex(),
            tokens: CodexTokenUsageState(),
            mcpCompletions: completionTrackerBuilder.makeTracker(rollouts: rollouts)
        )
    }
}
