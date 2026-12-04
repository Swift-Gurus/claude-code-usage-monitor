/**
 solid-name: StatuslineScriptLocating
 solid-category: abstraction
 solid-description: Contract for finding the statusline script an account's settings point to.
 */
protocol StatuslineScriptLocating {
    func scriptPath(forClaudeDir claudeDir: String) -> String?
}
