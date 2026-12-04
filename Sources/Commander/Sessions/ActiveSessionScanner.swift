import Foundation

/**
 solid-name: ActiveSessionScanner
 solid-category: service
 solid-description: Discovers running Claude Code processes launched by Commander and maps them to their JSONL conversation files, using
   the transcript each process has open or the most recent one of its project.
 */
struct ActiveSessionScanner: SessionFinding {
    private let processes: CommanderProcessFinding
    private let openFiles: OpenJSONLFileFinding
    private let recentFiles: MostRecentJSONLFinding
    private let projects: ClaudeProjectLocating

    init(
        processes: CommanderProcessFinding,
        openFiles: OpenJSONLFileFinding,
        recentFiles: MostRecentJSONLFinding,
        projects: ClaudeProjectLocating
    ) {
        self.processes = processes
        self.openFiles = openFiles
        self.recentFiles = recentFiles
        self.projects = projects
    }

    /// Find all running `claude` processes and resolve their JSONL session files.
    func findActiveSessions(projectsDir: URL?) -> [ActiveSession] {
        let pidToCwd = processes.findClaudeProcesses()

        // Find which .jsonl files each PID has open — avoids picking a CLI session's JSONL
        let pidToJSONL = openFiles.findOpenJSONLFiles(pids: Array(pidToCwd.keys))

        var sessions: [ActiveSession] = []
        for (pid, cwd) in pidToCwd {
            // Prefer the JSONL file actually open by this process
            let resolved: (URL, String)?
            if let jsonlPath = pidToJSONL[pid] {
                let url = URL(fileURLWithPath: jsonlPath)
                resolved = (url, url.deletingPathExtension().lastPathComponent)
            } else {
                // Fallback to most recent JSONL in project dir
                resolved = recentFiles.mostRecentJSONL(in: projects.projectDirectory(workingDir: cwd, projectsDir: projectsDir))
            }

            guard let (jsonlURL, sessionID) = resolved else { continue }

            sessions.append(ActiveSession(pid: pid, workingDir: cwd, jsonlURL: jsonlURL, sessionID: sessionID))
        }
        return sessions
    }
}
