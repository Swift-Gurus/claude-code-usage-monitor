import Foundation

/**
 solid-name: TranscriptActivityChecker
 solid-category: service
 solid-description: Treats an agent as recently active when its parent transcript or any subagent transcript, in the main folder or its
   worktree folders, was modified within the activity window.
 */
struct TranscriptActivityChecker: TranscriptActivityChecking {
    private let projects: ClaudeProjectLocating
    private let modificationDates: FileModificationDateReading
    private let directories: DirectoryLocating
    private let latestModification: LatestModificationFinding
    private let window: TimeInterval

    init(
        projects: ClaudeProjectLocating,
        modificationDates: FileModificationDateReading,
        directories: DirectoryLocating,
        latestModification: LatestModificationFinding,
        window: TimeInterval
    ) {
        self.projects = projects
        self.modificationDates = modificationDates
        self.directories = directories
        self.latestModification = latestModification
        self.window = window
    }

    func hasRecentActivity(for agent: AgentInfo, now: Date) -> Bool {
        // 26. Constructing url
        let parent = projects.transcriptURL(sessionID: agent.sessionID, workingDir: agent.workingDir, projectsDir: agent.projectsDir)

        // Check parent session JSONL mtime
        // 27.filtering/deciding active/non active
        if let modified = modificationDates.modificationDate(of: parent), now.timeIntervalSince(modified) < window {
            return true
        }

        // Check subagent JSONL mtimes (main dir + worktree dirs)
        let subagentDirs = directories.findSubagentDirs(
            sessionID: agent.sessionID,
            workingDir: agent.workingDir,
            projectsDir: agent.projectsDir
        )
        guard let latest = latestModification.latestModification(inDirectories: subagentDirs.map(\.dir)) else {
            return false
        }
        // 29. another filter of the agents
        // 30. deciding the window
        return now.timeIntervalSince(latest) < window
    }
}
