import Foundation

/**
 solid-name: WorktreeProjectLocating
 solid-category: abstraction
 solid-description: Contract for finding the worktree project directories that belong to a base working directory.
 */
protocol WorktreeProjectLocating {
    func findWorktreeProjectDirs(workingDir: String, projectsDir: URL) -> [(dir: URL, name: String)]
}

/**
 solid-name: WorktreeProjectLocator
 solid-category: service
 solid-description: Finds Claude worktree project directories named after the encoded base path followed by a worktree marker and name.
 */
struct WorktreeProjectLocator: WorktreeProjectLocating {
    private let fileSystem: FileSystemProviding
    private let pathEncoder: SessionPathEncoding

    init(fileSystem: FileSystemProviding, pathEncoder: SessionPathEncoding) {
        self.fileSystem = fileSystem
        self.pathEncoder = pathEncoder
    }

    /// Claude Code stores worktree subagent data under separate project dirs matching
    /// `{encodedBasePath}--claude-worktrees-{worktreeName}`.
    /// Returns (worktreeProjectDir, worktreeName) pairs.
    func findWorktreeProjectDirs(workingDir: String, projectsDir: URL) -> [(dir: URL, name: String)] {
        let prefix = pathEncoder.encodeProjectPath(workingDir) + "--claude-worktrees-"

        guard let entries = try? fileSystem.contentsOfDirectory(at: projectsDir, includingPropertiesForKeys: []) else {
            return []
        }

        return entries.compactMap { entry in
            let dirName = entry.lastPathComponent
            guard dirName.hasPrefix(prefix) else {
                return nil
            }
            return (entry, String(dirName.dropFirst(prefix.count)))
        }
    }
}
