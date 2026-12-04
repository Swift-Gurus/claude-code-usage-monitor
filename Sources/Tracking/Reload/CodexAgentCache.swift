import Foundation

/**
 solid-name: CodexAgentCache
 solid-category: service
 solid-description: Keeps the active Codex agents, refreshed on a background queue so Codex database and transcript I/O never runs on the main
   thread. The agents are published on the main thread and read there.
 */
final class CodexAgentCache: CodexAgentCaching, CodexAgentRefreshing {
    private(set) var agents: [AgentInfo] = []
    private let sessions: CodexSessionListing
    private let agentFactory: CodexAgentFactory
    private let clock: CurrentDateProviding
    private let queue: DispatchQueue

    init(sessions: CodexSessionListing, agentFactory: CodexAgentFactory, clock: CurrentDateProviding, queue: DispatchQueue) {
        self.sessions = sessions
        self.agentFactory = agentFactory
        self.clock = clock
        self.queue = queue
    }

    /// Refreshes `agents` on the queue so that Codex SQLite/JSONL I/O never executes on the main thread.
    func scheduleRefresh() {
        // 1. manages refresh session. the mechanics changes, this changes as well

        queue.async { [weak self, listing = sessions, factory = agentFactory, dates = clock] in
            let found = listing.findActiveSessions(now: dates.currentDate()).map { factory.makeAgent(from: $0) }
            DispatchQueue.main.async { [weak self] in
                self?.agents = found
            }
        }
    }
}
