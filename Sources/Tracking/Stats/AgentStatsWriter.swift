import Foundation

/**
 solid-name: AgentStatsWriter
 solid-category: service
 solid-description: Runs the subagent stats and parent tool stats writers for every agent that has a session and collects the details and
   tool counts found into one snapshot.
 */
struct AgentStatsWriter: AgentStatsWriting {
    private let subagents: SubagentStatsWriting
    private let parentTools: ParentToolStatsWriting

    init(subagents: SubagentStatsWriting, parentTools: ParentToolStatsWriting) {
        self.subagents = subagents
        self.parentTools = parentTools
    }

    func writeStats(for agents: [AgentInfo], day: String) -> AgentStatsSnapshot {
        var snapshot = AgentStatsSnapshot()
        // 33. writing agents, if the algorythm changes this changes as well.
        // 46. filtering
        for agent in agents where !agent.sessionID.isEmpty {
            guard let outcome = subagents.write(for: agent, day: day) else {
                continue
            }
            if !outcome.details.isEmpty {
                snapshot.subagentDetails[agent.pid] = outcome.details
            }
            let counts = parentTools.write(for: agent, in: outcome.dayDirectory)
            if !counts.isEmpty {
                snapshot.parentToolCounts[agent.pid] = counts
            }
        }
        return snapshot
    }
}
