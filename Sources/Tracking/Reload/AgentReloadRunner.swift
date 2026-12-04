import Foundation

/**
 solid-name: AgentReloadRunner
 solid-category: service
 solid-description: Coordinates reloads, allowing one at a time. The main thread state is snapshotted first, the agent list is loaded on the
   reload queue, the stats are written on the stats queue and the results are published on the main thread.
 */
final class AgentReloadRunner: AgentReloadRunning {
    private let pipeline: AgentReloadPipeline
    private let gate: ReloadGating
    private let queues: AgentTrackerQueues

    init(pipeline: AgentReloadPipeline, gate: ReloadGating, queues: AgentTrackerQueues) {
        self.pipeline = pipeline
        self.gate = gate
        self.queues = queues
    }

    func reload(
        accounts: [Account],
        completion: (() -> Void)?,
        onAgents: @escaping ([AgentInfo]) -> Void,
        onStats: @escaping (AgentStatsSnapshot) -> Void
    ) {
        // 2. Reaload coordination, state managin when is ok to reload
        // Drop the request if one is already queued; still call completion so callers
        // (e.g. refreshInFlight guards) don't hang forever.
        guard gate.tryAcquire() else {
            completion?()
            return
        }

        // Snapshot all main-thread state before leaving — avoids data races AND keeps
        // NSWorkspace.runningApplications (AppKit, main-thread only) off the background queue.
        let request = pipeline.requests.makeRequest(accounts: accounts)

        queues.reload.async { [weak self] in
            guard let self else {
                DispatchQueue.main.async { completion?() }
                return
            }
            reloadOnBackground(request, completion: completion, onAgents: onAgents, onStats: onStats)
        }
    }

    private func reloadOnBackground(
        _ request: AgentReloadRequest,
        completion: (() -> Void)?,
        onAgents: @escaping ([AgentInfo]) -> Void,
        onStats: @escaping (AgentStatsSnapshot) -> Void
    ) {
        let agents = pipeline.loader.loadAgents(for: request)

        // Push @Observable property update to main thread; then clear the guard and notify caller.
        DispatchQueue.main.async { [weak self] in
            onAgents(agents)
            self?.gate.release()
            completion?()
        }

        // Scan subagents on dedicated serial queue — prevents data races and blocks main thread
        queues.stats.async { [weak self] in
            guard let self else {
                return
            }
            let snapshot = pipeline.stats.writeStats(for: agents, day: request.day)
            DispatchQueue.main.async { onStats(snapshot) }
        }
    }
}
