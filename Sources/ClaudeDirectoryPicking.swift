import Foundation

/**
 solid-name: ClaudeDirectoryPicking
 solid-category: abstraction
 solid-description: Contract for asking the user to choose a .claude directory.
 */
protocol ClaudeDirectoryPicking {
    func pickClaudeDirectory() -> URL?
}
