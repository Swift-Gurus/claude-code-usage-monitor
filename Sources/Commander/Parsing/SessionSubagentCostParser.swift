import Foundation

/**
 solid-name: SessionSubagentCostParser
 solid-category: service
 solid-description: Merges per-model cost and line changes of a session's subagent directories (main and worktree) and its bare hook
   children.
 */
struct SessionSubagentCostParser: SessionSubagentCostParsing {
    private let projects: ClaudeProjectLocating
    private let directories: DirectoryLocating
    private let directoryCosts: SubagentDirectoryCostParsing
    private let bareChildren: BareChildLocating

    init(
        projects: ClaudeProjectLocating,
        directories: DirectoryLocating,
        directoryCosts: SubagentDirectoryCostParsing,
        bareChildren: BareChildLocating
    ) {
        self.projects = projects
        self.directories = directories
        self.directoryCosts = directoryCosts
        self.bareChildren = bareChildren
    }

    /// Checks main project dir and worktree project dirs.
    func parseSubagents(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: SourceModelStats] {
        let resolvedDir = projects.projectsDirectory(overriding: projectsDir)
        let allDirs = directories.findSubagentDirs(sessionID: sessionID, workingDir: workingDir, projectsDir: resolvedDir)

        var merged: [String: SourceModelStats] = [:]
        for (subDir, _) in allDirs {
            for (key, value) in directoryCosts.parseSubagents(in: subDir) {
                merged[key, default: SourceModelStats()].merge(value)
            }
        }

        // Include bare (hook) session costs from the project root directory
        let projectDir = projects.projectDirectory(workingDir: workingDir, projectsDir: resolvedDir)
        for child in bareChildren.parseBareChildren(parentSessionID: sessionID, in: projectDir) {
            let stats = SourceModelStats(cost: child.cost, linesAdded: child.linesAdded, linesRemoved: child.linesRemoved)
            merged[child.model, default: SourceModelStats()].merge(stats)
        }

        return merged
    }
}
