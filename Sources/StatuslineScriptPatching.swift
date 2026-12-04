/**
 solid-name: StatuslineScriptPatching
 solid-category: abstraction
 solid-description: Contract for rewriting an existing statusline script so it carries the current tracking block.
 */
protocol StatuslineScriptPatching {
    func patch(scriptAt path: String, usageDir: String) -> Bool
}
