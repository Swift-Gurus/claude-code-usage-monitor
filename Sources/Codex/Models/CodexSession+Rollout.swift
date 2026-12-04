extension CodexSession {
    /// A session described only by its rollout.
    init(rollout: CodexParsedRollout) {
        self.init(
            threadID: rollout.threadID,
            title: rollout.title,
            cwd: rollout.cwd,
            model: rollout.model,
            updatedAt: rollout.updatedAt,
            startedAt: rollout.startedAt,
            totalTokens: rollout.totalTokens,
            currentContextTokens: rollout.currentContextTokens,
            contextWindow: rollout.contextWindow,
            rateLimits: rollout.rateLimits
        )
    }
}
