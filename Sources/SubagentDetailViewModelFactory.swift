import Foundation

/**
 solid-name: SubagentDetailViewModelFactory
 solid-category: factory
 solid-description: Creates subagent detail view models with the Claude or Codex details loader built from the Claude transcript services.
 */
struct SubagentDetailViewModelFactory: SubagentDetailViewModelMaking {
    func makeViewModel(agent: AgentInfo, settings _: AppSettings, codexSessions: CodexSessionInspecting) -> SubagentDetailViewModel {
        SubagentDetailViewModel(
            agent: agent,
            loader: makeLoader(agent: agent, codexSessions: codexSessions),
            sorter: SubagentSorter()
        )
    }

    private func makeLoader(agent: AgentInfo, codexSessions: CodexSessionInspecting) -> SubagentDetailsLoading {
        if agent.source == .codex {
            return CodexSubagentDetailsLoader(
                threadID: agent.sessionID,
                codexSessions: codexSessions,
                mapper: CodexSubagentMapper()
            )
        }
        let services = ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices()
        return ClaudeSubagentDetailsLoader(
            agent: agent,
            scanner: SubagentTranscriptScanner(
                pathEncoder: services.pathEncoder,
                subagentParser: DefaultSubagentParser(
                    metaParser: services.subagentMeta,
                    detailParser: services.subagentDetails,
                    bareChildParser: services.bareChildren
                ),
                directoryLocator: services.directories
            )
        )
    }
}
