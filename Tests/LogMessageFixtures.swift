@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: LogMessageFixtures
 solid-category: test-fixture
 solid-description: Builds log messages with text, tool calls, thinking and resolved tool results for view model scenarios.
 */
struct LogMessageFixtures {
    func makeMessage(_ spec: LogMessageSpec) -> LogMessage {
        LogMessage(
            id: spec.id,
            role: spec.role,
            model: spec.model,
            timestamp: nil,
            thinking: spec.thinking,
            textContent: spec.text,
            toolCalls: spec.toolCalls,
            toolResultIDs: Set(spec.toolResults.keys),
            toolResponses: [:],
            toolResultContents: spec.toolResults,
            usage: nil
        )
    }

    func makeTodoWrite(id: String, statuses: [String]) -> LogToolCall {
        let todos = statuses.enumerated().map { TodoItem(content: "todo \($0.offset)", status: $0.element) }
        return LogToolCall(id: id, name: "TodoWrite", data: .todoWrite(TodoWriteToolData(todos: todos)))
    }

    func makePlanPrompt(id: String) -> LogToolCall {
        LogToolCall(id: id, name: "ExitPlanMode", data: .exitPlanMode(ExitPlanModeToolData(plan: "plan")))
    }
}
