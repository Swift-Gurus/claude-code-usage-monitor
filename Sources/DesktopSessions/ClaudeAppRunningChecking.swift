import Foundation

/**
 solid-name: ClaudeAppRunningChecking
 solid-category: abstraction
 solid-description: Contract for checking whether the Claude desktop app is running.
 */
protocol ClaudeAppRunningChecking {
    func isClaudeAppRunning() -> Bool
}
