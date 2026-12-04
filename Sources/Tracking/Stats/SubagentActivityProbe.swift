import Foundation

/**
 solid-name: SubagentActivityProbe
 solid-category: service
 solid-description: Finds the subagent folders of an agent, in the main project and its worktrees, and the latest modification across them and
   the other project transcripts, so bare session changes are noticed too.
 */
struct SubagentActivityProbe: SubagentActivityProbing {
    private let projects: ClaudeProjectLocating
    private let directories: DirectoryLocating
    private let latestModification: LatestModificationFinding

    init(projects: ClaudeProjectLocating, directories: DirectoryLocating, latestModification: LatestModificationFinding) {
        self.projects = projects
        self.directories = directories
        self.latestModification = latestModification
    }

    func activity(of agent: AgentInfo) -> SubagentActivity {
        // Find all subagent dirs: main project + worktree project dirs
        let subagentDirs = directories.findSubagentDirs(
            sessionID: agent.sessionID,
            workingDir: agent.workingDir,
            projectsDir: agent.projectsDir
        )
        // 34. constructing url
        let projectDir = projects.projectDirectory(workingDir: agent.workingDir, projectsDir: agent.projectsDir)
        // Compute max mtime from subagent dirs
        let subagentLatest = latestModification.latestModification(inDirectories: subagentDirs.map(\.dir))
        let projectLatest = latestModification.latestTranscriptModification(in: projectDir, excludingSessionID: agent.sessionID)
        return SubagentActivity(
            directories: subagentDirs,
            projectDir: projectDir,
            latestModification: max(subagentLatest ?? .distantPast, projectLatest ?? .distantPast)
        )
    }
}
