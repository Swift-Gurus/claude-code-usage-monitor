import Foundation

/**
 solid-name: AgentListLoader
 solid-category: service
 solid-description: Merges file based agents, desktop agents that are not already tracked and the cached Codex agents, queues the next Codex
   refresh, recalculates idle states and sorts the result by pid.
 */
struct AgentListLoader: AgentListLoading {
    private let fileAgents: FileAgentDiscovering
    private let desktopAgents: DesktopSessionAgentMapping
    private let codexRefresher: CodexAgentRefreshing
    private let idle: AgentIdleEvaluating

    init(
        fileAgents: FileAgentDiscovering,
        desktopAgents: DesktopSessionAgentMapping,
        codexRefresher: CodexAgentRefreshing,
        idle: AgentIdleEvaluating
    ) {
        self.fileAgents = fileAgents
        self.desktopAgents = desktopAgents
        self.codexRefresher = codexRefresher
        self.idle = idle
    }

    func loadAgents(for request: AgentReloadRequest) -> [AgentInfo] {
        var agents = fileAgents.discoverAgents(accounts: request.accounts, day: request.day)
        let trackedSessionIDs = Set(agents.map(\.sessionID))
        agents += desktopAgents.makeAgents(
            from: request.desktopSessions,
            excluding: trackedSessionIDs,
            account: request.accounts.first
        )
        // The cached Codex agents avoid blocking I/O here, a fresh background fetch is queued for the next cycle.
        agents += request.codexAgents
        codexRefresher.scheduleRefresh()
        return idle.reevaluate(agents).sorted { $0.pid < $1.pid }
    }
}
