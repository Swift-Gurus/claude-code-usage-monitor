import Foundation

/**
 solid-name: DesktopSessionAgentMapper
 solid-category: service
 solid-description: Builds agents for desktop app sessions. The usage comes from the session transcripts, the display model from the session
   model, and the process id from a stable hash of the session id.
 */
struct DesktopSessionAgentMapper: DesktopSessionAgentMapping {
    private let usageReader: DesktopSessionUsageReading
    private let models: ModelResolving
    private let pidGenerator: SyntheticPIDGenerating

    init(usageReader: DesktopSessionUsageReading, models: ModelResolving, pidGenerator: SyntheticPIDGenerating) {
        self.usageReader = usageReader
        self.models = models
        self.pidGenerator = pidGenerator
    }

    func makeAgents(from sessions: [DesktopSession], excluding trackedSessionIDs: Set<String>, account: Account?) -> [AgentInfo] {
        // 22. Creating Agents info from a different subset
        // Skip if already tracked via statusline (matched by cliSessionId)
        sessions
            .filter { !trackedSessionIDs.contains($0.cliSessionID) }
            .map { makeAgent(from: $0, account: account) }
    }

    private func makeAgent(from session: DesktopSession, account: Account?) -> AgentInfo {
        let usage = usageReader.usage(of: session)
        let model = models.resolve(modelID: session.model)
        return AgentInfo(
            // Use a stable synthetic PID from the session ID hash to avoid collision with real PIDs
            // 25. another syntetic PID
            pid: pidGenerator.generatePID(for: session.cliSessionID),
            // 24. Deciding display name
            model: session.model.isEmpty ? "Claude" : model.displayName,
            agentName: session.title,
            contextPercent: usage.contextPercent,
            contextWindow: model.contextWindowSize,
            cost: usage.cost,
            linesAdded: usage.linesAdded,
            linesRemoved: usage.linesRemoved,
            workingDir: session.cwd,
            sessionID: session.cliSessionID,
            durationMs: usage.durationMs,
            apiDurationMs: 0,
            updatedAt: session.lastActivityAt.timeIntervalSince1970,
            cpuUsage: 0,
            isIdle: false,
            source: .desktop,
            accountID: account?.id ?? UUID(),
            accountName: account?.name ?? "Default",
            claudeDir: account?.claudeDir ?? "",
            branch: session.branch,
            worktreeName: session.worktreeName
        )
    }
}
