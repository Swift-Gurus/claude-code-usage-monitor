import Foundation

/**
 solid-name: WorktreeNameExtracting
 solid-category: abstraction
 solid-description: Contract for reading the git worktree name out of a working directory path, empty when the path is not a worktree.
 */
protocol WorktreeNameExtracting {
    func worktreeName(from path: String) -> String
}
