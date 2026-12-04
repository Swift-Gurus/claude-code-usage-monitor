import Foundation

/**
 solid-name: AgentIdleEvaluator
 solid-category: service
 solid-description: Marks an agent active when it was updated within the window or its transcripts changed within the window, otherwise idle.
   Agents whose state does not change are returned untouched.
 */
struct AgentIdleEvaluator: AgentIdleEvaluating {
    private let activity: TranscriptActivityChecking
    private let clock: CurrentDateProviding
    private let window: TimeInterval

    init(activity: TranscriptActivityChecking, clock: CurrentDateProviding, window: TimeInterval) {
        self.activity = activity
        self.clock = clock
        self.window = window
    }

    func reevaluate(_ agents: [AgentInfo]) -> [AgentInfo] {
        // Check JSONL activity: if parent or any subagent JSONL modified within 60s, agent is active
        let now = clock.currentDate()
        let activePIDs = Set(
            agents.filter { !$0.sessionID.isEmpty && activity.hasRecentActivity(for: $0, now: now) }.map(\.pid)
        )
        // Re-evaluate idle: agent is active if recently updated OR JSONL recently modified
        return agents.map { agent in
            // 31. deciding what the weindo
            let recentlyUpdated = clock.currentDate().timeIntervalSince1970 - agent.updatedAt < window
            // 32. deciding the what is idle
            let idle = !recentlyUpdated && !activePIDs.contains(agent.pid)
            return idle == agent.isIdle ? agent : agent.withIdle(idle)
        }
    }
}
