@testable import ClaudeUsageBarLib

/**
 solid-name: ClaudeAppRunningCheckerStub
 solid-category: test-double
 solid-description: Reports a fixed running state of the Claude desktop app.
 */
struct ClaudeAppRunningCheckerStub: ClaudeAppRunningChecking {
    let isRunning: Bool

    func isClaudeAppRunning() -> Bool {
        isRunning
    }
}
