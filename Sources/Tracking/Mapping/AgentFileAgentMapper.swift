import Foundation

/**
 solid-name: AgentFileAgentMapper
 solid-category: service
 solid-description: Maps the fields of an agent file to an AgentInfo. The worktree name is read from the reported directory before the project
   root resolution strips it. The idle state is recalculated later.
 */
struct AgentFileAgentMapper: AgentFileAgentMapping {
    private let projectRoots: ProjectRootResolving
    private let worktrees: WorktreeNameExtracting

    init(projectRoots: ProjectRootResolving, worktrees: WorktreeNameExtracting) {
        self.projectRoots = projectRoots
        self.worktrees = worktrees
    }

    func makeAgent(from candidate: AgentCandidate) -> AgentInfo {
        // 19. mapping to AgentInfo
        let json = candidate.json
        let account = candidate.account
        return AgentInfo(
            pid: json.pid,
            model: json.model,
            agentName: json.agentName,
            contextPercent: json.contextPercent,
            contextWindow: json.contextWindow ?? 0,
            cost: json.cost,
            linesAdded: json.linesAdded,
            linesRemoved: json.linesRemoved,
            workingDir: resolvedDirectory(of: json, account: account),
            sessionID: json.sessionID,
            durationMs: json.durationMs ?? 0,
            apiDurationMs: json.apiDurationMs ?? 0,
            updatedAt: json.updatedAt,
            cpuUsage: 0,
            isIdle: true, // recalculated later
            source: candidate.source,
            accountID: account.id,
            accountName: account.name,
            claudeDir: account.claudeDir,
            rateLimits: json.rateLimits,
            // Extract worktree info from original path BEFORE resolution strips it
            worktreeName: worktrees.worktreeName(from: json.workingDir)
        )
    }

    /// The statusline may report a subdirectory, so the project root owning the transcript is resolved.
    private func resolvedDirectory(of json: AgentFileData, account: Account) -> String {
        guard !json.sessionID.isEmpty else {
            return json.workingDir
        }
        return projectRoots.resolveProjectRoot(
            workingDir: json.workingDir,
            sessionID: json.sessionID,
            projectsDir: account.projectsDir
        )
    }
}
