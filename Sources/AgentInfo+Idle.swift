import Foundation

extension AgentInfo {
    /// Copy of this agent with only the idle flag replaced.
    func withIdle(_ idle: Bool) -> AgentInfo {
        AgentInfo(
            pid: pid,
            model: model,
            agentName: agentName,
            contextPercent: contextPercent,
            contextWindow: contextWindow,
            cost: cost,
            linesAdded: linesAdded,
            linesRemoved: linesRemoved,
            workingDir: workingDir,
            sessionID: sessionID,
            durationMs: durationMs,
            apiDurationMs: apiDurationMs,
            updatedAt: updatedAt,
            cpuUsage: cpuUsage,
            isIdle: idle,
            source: source,
            accountID: accountID,
            accountName: accountName,
            claudeDir: claudeDir,
            rateLimits: rateLimits,
            branch: branch,
            worktreeName: worktreeName,
            tokensUsed: tokensUsed
        )
    }
}
