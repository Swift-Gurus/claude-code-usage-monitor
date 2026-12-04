import Foundation

/**
 solid-name: SubagentLogURLLocating
 solid-category: abstraction
 solid-description: Contract for locating the transcript of a subagent of a Claude session.
 */
protocol SubagentLogURLLocating {
    func subagentURL(agent: AgentInfo, subagentID: String) -> URL
}

/**
 solid-name: SubagentLogURLLocator
 solid-category: service
 solid-description: Finds a subagent transcript in the main subagents folder, then in worktree folders, then as a bare transcript in the project
   root, falling back to the main folder path.
 */
struct SubagentLogURLLocator: SubagentLogURLLocating {
    private let projects: ClaudeProjectLocating
    private let fileSystem: FileSystemProviding
    private let directoryLocator: DirectoryLocating

    init(projects: ClaudeProjectLocating, fileSystem: FileSystemProviding, directoryLocator: DirectoryLocating) {
        self.projects = projects
        self.fileSystem = fileSystem
        self.directoryLocator = directoryLocator
    }

    func subagentURL(agent: AgentInfo, subagentID: String) -> URL {
        let projectDir = projects.projectDirectory(workingDir: agent.workingDir, projectsDir: agent.projectsDir)
        let fileName = "\(subagentID).jsonl"
        let mainURL = projectDir
            .appendingPathComponent(agent.sessionID)
            .appendingPathComponent("subagents")
            .appendingPathComponent(fileName)

        let worktreeDirs = directoryLocator.findSubagentDirs(
            sessionID: agent.sessionID,
            workingDir: agent.workingDir,
            projectsDir: agent.projectsDir
        )
        // Main project dir first, then worktree project dirs, then bare (hook) sessions at the project root.
        let candidates = [mainURL]
            + worktreeDirs.map { $0.dir.appendingPathComponent(fileName) }
            + [projectDir.appendingPathComponent(fileName)]
        return candidates.first { fileSystem.fileExists(atPath: $0.path) } ?? mainURL
    }
}
