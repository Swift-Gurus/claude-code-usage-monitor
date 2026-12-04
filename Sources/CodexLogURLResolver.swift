import Foundation

/**
 solid-name: CodexLogURLResolving
 solid-category: abstraction
 solid-description: Contract for resolving the rollout location of a Codex agent log target.
 */
protocol CodexLogURLResolving {
    func resolveURL(agent: AgentInfo, target: LogTarget) -> URL
}

/**
 solid-name: CodexLogURLResolver
 solid-category: service
 solid-description: Resolves a Codex agent target to the rollout file of its thread, falling back to the Codex sessions directory.
 */
struct CodexLogURLResolver: CodexLogURLResolving {
    private let inspectorMaker: CodexSessionInspectorMaking

    init(inspectorMaker: CodexSessionInspectorMaking) {
        self.inspectorMaker = inspectorMaker
    }

    func resolveURL(agent: AgentInfo, target: LogTarget) -> URL {
        let threadID: String = if case let .codexSession(session) = target {
            session.threadID
        } else {
            agent.sessionID
        }
        let paths = CodexPaths(homeDirectory: URL(fileURLWithPath: agent.claudeDir))
        return inspectorMaker.makeInspector(paths: paths).rolloutURL(threadID: threadID) ?? paths.sessionsDirectory
    }
}
