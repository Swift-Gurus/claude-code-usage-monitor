import Foundation

struct CodexAgentFactory {
    static let defaultPIDOffset = 2_000_000

    let accountID: UUID
    let accountName: String
    let claudeDir: String
    let pidGenerator: SyntheticPIDGenerating

    func makeAgent(from session: CodexSession) -> AgentInfo {
        AgentInfo(
            pid: pidGenerator.generatePID(for: session.threadID),
            model: session.model.isEmpty ? "Codex" : session.model,
            agentName: session.title,
            contextPercent: contextPercent(for: session),
            contextWindow: session.contextWindow,
            cost: 0,
            linesAdded: 0,
            linesRemoved: 0,
            workingDir: session.cwd,
            sessionID: session.threadID,
            durationMs: max(0, session.updatedAt.timeIntervalSince(session.startedAt) * 1_000),
            apiDurationMs: 0,
            updatedAt: session.updatedAt.timeIntervalSince1970,
            cpuUsage: 0,
            isIdle: false,
            source: .codex,
            accountID: accountID,
            accountName: accountName,
            claudeDir: claudeDir,
            rateLimits: session.rateLimits,
            tokensUsed: session.totalTokens
        )
    }

    private func contextPercent(for session: CodexSession) -> Int {
        guard session.contextWindow > 0 else {
            return 0
        }
        return min(100, Int(Double(session.currentContextTokens) / Double(session.contextWindow) * 100))
    }
}
