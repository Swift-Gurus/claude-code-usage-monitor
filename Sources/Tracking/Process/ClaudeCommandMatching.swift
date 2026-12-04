import Foundation

/**
 solid-name: ClaudeCommandMatching
 solid-category: abstraction
 solid-description: Contract for deciding whether a process command belongs to a Claude process.
 */
protocol ClaudeCommandMatching {
    func isClaude(command: String) -> Bool
}
