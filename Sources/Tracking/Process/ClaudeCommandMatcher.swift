import Foundation

/**
 solid-name: ClaudeCommandMatcher
 solid-category: service
 solid-description: Recognizes a Claude process by the word claude in its command name.
 */
struct ClaudeCommandMatcher: ClaudeCommandMatching {
    func isClaude(command: String) -> Bool {
        // 13. Filtering the result, if name changes or differnet candidate to check -> class need to change
        command.contains("claude")
    }
}
