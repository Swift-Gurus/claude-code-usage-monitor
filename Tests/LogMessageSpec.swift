@testable import ClaudeUsageBarLib

/**
 solid-name: LogMessageSpec
 solid-category: test-fixture
 solid-description: Describes the id, role and optional content of a log message a scenario needs.
 */
struct LogMessageSpec {
    let id: String
    let role: LogRole
    var model: String?
    var thinking: String?
    var text: [String] = []
    var toolCalls: [LogToolCall] = []
    var toolResults: [String: String] = [:]
}
