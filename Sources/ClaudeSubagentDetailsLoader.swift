import Foundation

/**
 solid-name: ClaudeSubagentDetailsLoader
 solid-category: utility
 solid-stack: [structured-concurrency]
 solid-description: Loads Claude subagent details and parent tool counts from the usage files or the session transcripts off the main actor.
 */
struct ClaudeSubagentDetailsLoader: SubagentDetailsLoading {
    private let agent: AgentInfo
    private let scanner: SubagentTranscriptScanning

    init(agent: AgentInfo, scanner: SubagentTranscriptScanning) {
        self.agent = agent
        self.scanner = scanner
    }

    func load(current: SubagentDetailsSnapshot) async -> SubagentDetailsSnapshot {
        let dir = usageDirectory()
        let pid = agent.pid
        let sessionID = agent.sessionID
        let workingDir = agent.workingDir
        let projectsDir = agent.projectsDir
        let transcriptScanner = scanner

        let (details, tools) = await Task.detached(priority: .utility) {
            var details = (try? Data(contentsOf: dir.appendingPathComponent("\(pid).subagent-details.json")))
                .flatMap { try? JSONDecoder().decode([SubagentInfo].self, from: $0) } ?? []
            let tools = (try? Data(contentsOf: dir.appendingPathComponent("\(pid).parent-tools.json")))
                .flatMap { try? JSONDecoder().decode([String: Int].self, from: $0) } ?? [:]

            if details.isEmpty, !sessionID.isEmpty {
                details = transcriptScanner.scanSubagents(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
            }

            return (details, tools)
        }.value

        var snapshot = current
        if !details.isEmpty {
            snapshot.subagents = details
        }
        if !tools.isEmpty {
            snapshot.parentTools = tools
        }
        return snapshot
    }

    private func usageDirectory() -> URL {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())

        let base = URL(fileURLWithPath: agent.claudeDir).appendingPathComponent("usage")
        let usageDir: URL = switch agent.source {
        case .cli, .desktop, .codex:
            base

        case .commander:
            base.appendingPathComponent("commander")
        }
        return usageDir.appendingPathComponent(today)
    }
}
