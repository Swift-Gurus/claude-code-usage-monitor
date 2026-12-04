import Foundation

/**
 solid-name: AgentListLoaderFactory
 solid-category: factory
 solid-description: Builds the agent list loader from the file agent discoverer, the desktop session mapper and the idle evaluator.
 */
struct AgentListLoaderFactory {
    func makeLoader(transcripts: ClaudeTranscriptServices, codexRefresher: CodexAgentRefreshing) -> AgentListLoading {
        AgentListLoader(
            fileAgents: FileAgentDiscovererFactory().makeDiscoverer(transcripts: transcripts),
            desktopAgents: DesktopSessionAgentMapperFactory().makeMapper(transcripts: transcripts),
            codexRefresher: codexRefresher,
            idle: AgentIdleEvaluatorFactory().makeEvaluator(transcripts: transcripts)
        )
    }
}
