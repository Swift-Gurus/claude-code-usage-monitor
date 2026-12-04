@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: AgentInfoStub
 solid-category: test-double
 solid-description: Creates minimal agents identified by their pid.
 */
struct AgentInfoStub {
    func makeAgent(pid: Int) -> AgentInfo {
        makeAgent(pid: pid, sessionID: "s", updatedAt: 0)
    }

    func makeAgent(pid: Int, sessionID: String, updatedAt: TimeInterval) -> AgentInfo {
        AgentInfo(
            pid: pid,
            model: "m",
            agentName: "",
            contextPercent: 0,
            contextWindow: 0,
            cost: 0,
            linesAdded: 0,
            linesRemoved: 0,
            workingDir: "/x",
            sessionID: sessionID,
            durationMs: 0,
            apiDurationMs: 0,
            updatedAt: updatedAt,
            cpuUsage: 0,
            isIdle: true,
            source: .cli
        )
    }
}
