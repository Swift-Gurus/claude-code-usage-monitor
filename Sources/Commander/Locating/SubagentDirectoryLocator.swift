import Foundation

/**
 solid-name: SubagentDirectoryLocator
 solid-category: service
 solid-description: Finds every subagents directory of a session, in the main project folder and in its worktree project folders. The main
   folder is reported without a worktree name.
 */
struct SubagentDirectoryLocator: DirectoryLocating {
    private let fileSystem: FileSystemProviding
    private let pathEncoder: SessionPathEncoding
    private let worktrees: WorktreeProjectLocating

    init(fileSystem: FileSystemProviding, pathEncoder: SessionPathEncoding, worktrees: WorktreeProjectLocating) {
        self.fileSystem = fileSystem
        self.pathEncoder = pathEncoder
        self.worktrees = worktrees
    }

    func findSubagentDirs(sessionID: String, workingDir: String, projectsDir: URL) -> [(dir: URL, worktreeName: String?)] {
        var results: [(dir: URL, worktreeName: String?)] = []

        // Check main project dir
        let mainProject = projectsDir.appendingPathComponent(pathEncoder.encodeProjectPath(workingDir))
        if let mainSubagents = existingSubagentsDir(in: mainProject, sessionID: sessionID) {
            results.append((mainSubagents, nil))
        }

        // Check worktree project dirs
        for (wtDir, wtName) in worktrees.findWorktreeProjectDirs(workingDir: workingDir, projectsDir: projectsDir) {
            if let wtSubagents = existingSubagentsDir(in: wtDir, sessionID: sessionID) {
                results.append((wtSubagents, wtName))
            }
        }

        return results
    }

    private func existingSubagentsDir(in projectDir: URL, sessionID: String) -> URL? {
        let subagents = projectDir
            .appendingPathComponent(sessionID)
            .appendingPathComponent("subagents")
        return fileSystem.fileExists(atPath: subagents.path) ? subagents : nil
    }
}
