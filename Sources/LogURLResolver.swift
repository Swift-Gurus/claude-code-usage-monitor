import Foundation

/**
 solid-name: LogURLResolving
 solid-category: abstraction
 solid-description: Contract for resolving agent log target URLs. Determines the filesystem path to a JSONL log file
   for a parent session or subagent. Separated from LogParser to isolate URL resolution from message parsing.
 */
protocol LogURLResolving {
    func resolveURL(agent: AgentInfo, target: LogTarget) -> URL
    func mostRecentJSONL(in dir: URL) -> URL?
}

/**
 solid-name: LogURLResolver
 solid-category: service
 solid-description: Resolves agent log targets to filesystem URLs for JSONL files by routing Codex agents, Claude subagents and Claude parent
   sessions to their locators. Also provides most-recent-file lookup for directory-based discovery.
 */
struct LogURLResolver: LogURLResolving {
    private let projects: ClaudeProjectLocating
    private let subagentLocator: SubagentLogURLLocating
    private let codexResolver: CodexLogURLResolving
    private let recentFinder: MostRecentJSONLFinding

    init(
        projects: ClaudeProjectLocating,
        subagentLocator: SubagentLogURLLocating,
        codexResolver: CodexLogURLResolving,
        recentFinder: MostRecentJSONLFinding
    ) {
        self.projects = projects
        self.subagentLocator = subagentLocator
        self.codexResolver = codexResolver
        self.recentFinder = recentFinder
    }

    func resolveURL(agent: AgentInfo, target: LogTarget) -> URL {
        if agent.source == .codex {
            return codexResolver.resolveURL(agent: agent, target: target)
        }
        if case let .subagent(sub) = target {
            return subagentLocator.subagentURL(agent: agent, subagentID: sub.agentID)
        }
        return projects.transcriptURL(sessionID: agent.sessionID, workingDir: agent.workingDir, projectsDir: agent.projectsDir)
    }

    func mostRecentJSONL(in dir: URL) -> URL? {
        recentFinder.mostRecentJSONL(in: dir)?.0
    }
}
