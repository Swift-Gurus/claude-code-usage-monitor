/**
 solid-name: ClaudeDirectoryDetecting
 solid-category: abstraction
 solid-description: Contract for finding .claude directories that exist on this machine.
 */
protocol ClaudeDirectoryDetecting {
    func detectClaudeDirs() -> [String]
}
