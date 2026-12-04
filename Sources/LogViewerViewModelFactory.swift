import Foundation

/**
 solid-name: LogViewerViewModelFactory
 solid-category: factory
 solid-description: Creates log viewer view models, choosing the Codex or Claude log parser by agent source.
 */
struct LogViewerViewModelFactory: LogViewerViewModelMaking {
    func makeViewModel(agent: AgentInfo, target: LogTarget) -> LogViewerViewModel {
        LogViewerViewModel(
            location: LogFileLocation(agent: agent, target: target, urlResolver: LogURLResolverFactory().makeResolver()),
            snapshots: CachedLogSnapshotLoader(
                parser: makeParser(for: agent),
                fileSystem: FileManager.default,
                stateBuilder: LogDerivedStateBuilder()
            ),
            roleLabeler: LogRoleLabeler(modelResolver: ClaudeModelAdapter()),
            lifecycle: LogViewLifecycle()
        )
    }

    private func makeParser(for agent: AgentInfo) -> LogMessageParsing {
        if agent.source == .codex {
            return CodexLogParserFactory().makeParser(includeTokenUsageMessages: true)
        }
        return ClaudeLogParserFactory().makeParser()
    }
}
