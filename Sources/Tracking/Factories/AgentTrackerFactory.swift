import Foundation

/**
 solid-name: AgentTrackerFactory
 solid-category: factory
 solid-description: Builds the agent tracker with its reload pipeline, Codex cache, queues and reload gate. The composition root and previews use
   it instead of constructing tracker collaborators.
 */
public struct AgentTrackerFactory {
    public init() {}

    public func makeTracker(accounts: [Account] = [.default]) -> AgentTracker {
        makeTracker(
            accounts: accounts,
            codexSessions: CodexSessionRepositoryFactory().makeDefaultRepository(),
            desktopSessions: DesktopAppScannerFactory().makeScanner()
        )
    }

    func makeTracker(
        accounts: [Account],
        codexSessions: CodexSessionInspecting,
        desktopSessions: DesktopSessionScanning
    ) -> AgentTracker {
        let transcripts = ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices()
        let codexCache = CodexAgentCacheFactory().makeCache(sessions: codexSessions)
        let pipeline = AgentReloadPipeline(
            requests: AgentReloadRequestBuilder(
                clock: SystemCurrentDateProvider(),
                days: DayFormatter(),
                codexAgents: codexCache,
                desktopSessions: desktopSessions
            ),
            loader: AgentListLoaderFactory().makeLoader(transcripts: transcripts, codexRefresher: codexCache),
            stats: AgentStatsWriterFactory().makeWriter(transcripts: transcripts)
        )
        codexCache.scheduleRefresh()
        let queues = AgentTrackerQueues(
            reload: DispatchQueue(label: "com.swiftgurus.agentReload", qos: .userInitiated),
            stats: DispatchQueue(label: "com.swiftgurus.subagentScanner", qos: .utility)
        )
        return AgentTracker(
            accounts: accounts,
            codexSessions: codexSessions,
            runner: AgentReloadRunner(pipeline: pipeline, gate: ReloadGate(), queues: queues)
        )
    }
}
