import Foundation

/**
 solid-name: DirectoryLocating
 solid-category: abstraction
 solid-description: Contract for locating a session's subagent directories.
 */
protocol DirectoryLocating {
    func findSubagentDirs(sessionID: String, workingDir: String, projectsDir: URL) -> [(dir: URL, worktreeName: String?)]
}
